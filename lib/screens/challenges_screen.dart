import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/challenge_provider.dart';
import 'create_challenge_screen.dart';
import 'challenge_detail_screen.dart';

class ChallengesScreen extends StatefulWidget {
  const ChallengesScreen({super.key});

  @override
  State<ChallengesScreen> createState() => _ChallengesScreenState();
}

class _ChallengesScreenState extends State<ChallengesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ChallengeProvider>().loadChallenges();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Consumer<ChallengeProvider>(
      builder: (_, provider, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Challenges', style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
              FilledButton.icon(
                onPressed: () async {
                  final result = await Navigator.push<String>(
                    context,
                    MaterialPageRoute(builder: (_) => const CreateChallengeScreen()),
                  );
                  if (result != null && context.mounted) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => ChallengeDetailScreen(challengeId: result)),
                    );
                  }
                },
                icon: const Icon(Icons.add, size: 18),
                label: const Text('New'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: provider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : provider.challenges.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.emoji_events_outlined, size: 48, color: Colors.grey[600]),
                            const SizedBox(height: 12),
                            Text('No challenges yet', style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey[500])),
                            const SizedBox(height: 4),
                            Text('Create your first one!', style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey[600])),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: () => provider.loadChallenges(),
                        child: ListView.builder(
                          itemCount: provider.challenges.length,
                          itemBuilder: (context, index) {
                            final c = provider.challenges[index];
                            return Card(
                              margin: const EdgeInsets.only(bottom: 8),
                              child: ListTile(
                                title: Text(c['title'] ?? '', style: const TextStyle(fontWeight: FontWeight.w600)),
                                subtitle: Text(c['scoring'] ?? '', style: TextStyle(color: Colors.grey[500])),
                                trailing: const Icon(Icons.chevron_right),
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (_) => ChallengeDetailScreen(challengeId: c['id'])),
                                  );
                                },
                              ),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}