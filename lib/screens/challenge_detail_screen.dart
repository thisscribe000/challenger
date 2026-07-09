import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/challenge_provider.dart';
import '../widgets/activity_feed.dart';
import '../widgets/leaderboard.dart';
import '../widgets/entry_dialog.dart';
import '../widgets/approval_queue.dart';
import '../widgets/responsive_modal.dart';
import 'resolution_screen.dart';

class ChallengeDetailScreen extends StatefulWidget {
  final String challengeId;

  const ChallengeDetailScreen({super.key, required this.challengeId});

  @override
  State<ChallengeDetailScreen> createState() => _ChallengeDetailScreenState();
}

class _ChallengeDetailScreenState extends State<ChallengeDetailScreen> with SingleTickerProviderStateMixin {
  TabController? _tabController;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<ChallengeProvider>();
      provider.loadChallengeDetail(widget.challengeId).then((_) {
        if (provider.currentChallenge?['peer_approval_required'] == true) {
          provider.loadPendingApprovals(widget.challengeId);
        }
        if (mounted) _initTabController();
      });
    });
  }

  void _initTabController() {
    final hasApprovals = context.read<ChallengeProvider>().currentChallenge?['peer_approval_required'] == true;
    _tabController?.dispose();
    _tabController = TabController(length: hasApprovals ? 3 : 2, vsync: this);
    setState(() {});
  }

  @override
  void dispose() {
    _tabController?.dispose();
    super.dispose();
  }

  void _showEntryDialog() {
    final provider = context.read<ChallengeProvider>();
    final participation = provider.myParticipation;
    final challenge = provider.currentChallenge;
    if (participation == null || challenge == null) return;

    showResponsiveBottomSheet(
      context: context,
      builder: (_) => EntryDialog(
        participantId: participation['id'],
        challengeId: widget.challengeId,
        proofRequired: challenge['proof_required'] ?? false,
        peerApprovalRequired: challenge['peer_approval_required'] ?? false,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ChallengeProvider>(
      builder: (_, provider, _) {
        final challenge = provider.currentChallenge;
        final participation = provider.myParticipation;
        final hasApprovals = challenge?['peer_approval_required'] == true;

        if (provider.isLoading && challenge == null) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }

        if (challenge == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Challenge')),
            body: const Center(child: Text('Challenge not found')),
          );
        }

        if (_tabController == null || (_tabController!.length != (hasApprovals ? 3 : 2))) {
          _initTabController();
        }

        final currentUserId = context.read<AuthProvider>().user?.id;
        final isCreator = challenge['creator_id'] == currentUserId;
        final canResolve = isCreator && challenge['resolved'] != true;

        return Scaffold(
          appBar: AppBar(
            title: Text(challenge['title'] ?? 'Challenge'),
            actions: [
              if (canResolve)
                TextButton(
                  onPressed: () async {
                    await provider.resolveChallenge();
                    if (context.mounted) {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (_) => ResolutionScreen(challengeId: widget.challengeId)),
                      );
                    }
                  },
                  child: const Text('End Challenge'),
                ),
            ],
            bottom: _tabController != null ? TabBar(
              controller: _tabController,
              tabs: [
                const Tab(text: 'Activity'),
                const Tab(text: 'Leaderboard'),
                if (hasApprovals) const Tab(text: 'Approvals'),
              ],
            ) : null,
          ),
          body: _tabController != null ? TabBarView(
            controller: _tabController,
            children: [
              ActivityFeed(events: provider.activityFeed),
              Leaderboard(participants: provider.leaderboard, challenge: challenge),
              if (hasApprovals) const ApprovalQueue(),
            ],
          ) : const SizedBox.shrink(),
          floatingActionButton: participation != null
              ? FloatingActionButton(
                  onPressed: _showEntryDialog,
                  child: const Icon(Icons.add),
                )
              : null,
        );
      },
    );
  }
}