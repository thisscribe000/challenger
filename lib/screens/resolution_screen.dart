import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/challenge_provider.dart';
import '../providers/notification_provider.dart';
import '../widgets/feedback_dialog.dart';
import '../widgets/responsive_modal.dart';

class ResolutionScreen extends StatefulWidget {
  final String challengeId;

  const ResolutionScreen({super.key, required this.challengeId});

  @override
  State<ResolutionScreen> createState() => _ResolutionScreenState();
}

class _ResolutionScreenState extends State<ResolutionScreen> with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
    _scaleAnim = CurvedAnimation(parent: _animController, curve: Curves.elasticOut);
    _animController.forward();
    _checkFeedback();
    _requestPushPermission();
  }

  Future<void> _checkFeedback() async {
    final provider = context.read<ChallengeProvider>();
    final userId = context.read<AuthProvider>().user?.id;
    if (userId == null) return;

    await Future.delayed(const Duration(milliseconds: 500));

    final isFirst = await provider.isFirstResolvedChallenge(userId);
    final alreadyGiven = await provider.hasFeedback(widget.challengeId);

    if (isFirst && !alreadyGiven && mounted) {
      showResponsiveBottomSheet(
        context: context,
        builder: (_) => FeedbackDialog(
          challengeId: widget.challengeId,
          onSubmit: (reaction, comment) => provider.submitFeedback(
            challengeId: widget.challengeId,
            reaction: reaction,
            comment: comment,
          ),
        ),
      );
    }
  }

  Future<void> _requestPushPermission() async {
    await context.read<NotificationProvider>().requestPermission();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Consumer<ChallengeProvider>(
      builder: (_, provider, _) {
        final challenge = provider.currentChallenge;
        final leaderboard = provider.leaderboard;

        if (challenge == null) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }

        final winnerId = challenge['winner_id'];
        final winner = leaderboard.isNotEmpty ? (leaderboard.first['users'] as Map<String, dynamic>?) : null;
        final winnerName = winner?['display_name'] ?? winner?['username'] ?? 'Unknown';
        final isTeamVsTeam = challenge['scoring'] == 'team_vs_team';

        return Scaffold(
          appBar: AppBar(title: const Text('Challenge Complete')),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                ScaleTransition(
                  scale: _scaleAnim,
                  child: Icon(Icons.emoji_events, size: 80, color: Colors.amber[600]),
                ),
                const SizedBox(height: 16),
                Text('Challenge Complete!', style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                if (isTeamVsTeam)
                  Text('${challenge['team_a_name'] ?? 'Team A'} vs ${challenge['team_b_name'] ?? 'Team B'}', style: theme.textTheme.titleMedium?.copyWith(color: Colors.grey[400]))
                else
                  Text('Winner', style: theme.textTheme.titleMedium?.copyWith(color: Colors.grey[400])),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [Colors.amber.shade700, Colors.orange.shade800]),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 36,
                        backgroundColor: Colors.white,
                        child: Text(winnerName[0].toUpperCase(), style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.amber[800])),
                      ),
                      const SizedBox(height: 12),
                      Text(winnerName, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
                      const SizedBox(height: 4),
                      Text(isTeamVsTeam ? 'Winning Team' : 'Winner', style: TextStyle(color: Colors.white.withValues(alpha: 0.8))),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Text('Final Standings', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                ...leaderboard.asMap().entries.map((entry) {
                  final p = entry.value;
                  final user = p['users'] as Map<String, dynamic>?;
                  final score = (p['score'] as num?)?.toDouble() ?? 0;
                  final username = user?['display_name'] ?? user?['username'] ?? 'Unknown';
                  final isWinner = p['user_id'] == winnerId;
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor: isWinner ? Colors.amber : theme.colorScheme.surfaceContainerHighest,
                      child: Text('${entry.key + 1}', style: TextStyle(fontWeight: FontWeight.bold, color: isWinner ? Colors.black : Colors.white)),
                    ),
                    title: Text(username, style: TextStyle(fontWeight: isWinner ? FontWeight.bold : FontWeight.normal)),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(score.toStringAsFixed(0), style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                        if (isWinner) ...[const SizedBox(width: 8), Icon(Icons.emoji_events, size: 20, color: Colors.amber[600])],
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }
}