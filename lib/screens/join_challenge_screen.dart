import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/challenge_provider.dart';
import '../services/challenge_service.dart';

class JoinChallengeScreen extends StatefulWidget {
  final String challengeId;

  const JoinChallengeScreen({super.key, required this.challengeId});

  @override
  State<JoinChallengeScreen> createState() => _JoinChallengeScreenState();
}

class _JoinChallengeScreenState extends State<JoinChallengeScreen> {
  final _service = ChallengeService();
  Map<String, dynamic>? _challenge;
  bool _loading = true;
  String? _selectedTeam;

  @override
  void initState() {
    super.initState();
    _loadChallenge();
  }

  Future<void> _loadChallenge() async {
    final challenge = await _service.getChallenge(widget.challengeId);
    setState(() {
      _challenge = challenge;
      _loading = false;
    });
  }

  Future<void> _join() async {
    final provider = context.read<ChallengeProvider>();
    final success = await provider.joinChallenge(
      challengeId: widget.challengeId,
      team: _selectedTeam,
    );
    if (success && mounted) {
      Navigator.of(context).popUntil((r) => r.isFirst);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (_loading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Join Challenge')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_challenge == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Join Challenge')),
        body: const Center(child: Text('Challenge not found')),
      );
    }

    final challenge = _challenge!;
    final isTeamVsTeam = challenge['scoring'] == 'team_vs_team';

    return Scaffold(
      appBar: AppBar(title: const Text('Join Challenge')),
      body: Consumer<ChallengeProvider>(
        builder: (_, provider, _) => Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(challenge['title'] ?? '', style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
              if (challenge['description'] != null) ...[
                const SizedBox(height: 8),
                Text(challenge['description'], style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey[400])),
              ],
              const SizedBox(height: 24),
              if (challenge['handicap_enabled'] == true) ...[
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.trending_up, color: theme.colorScheme.primary),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Handicap gives weaker players a head start so everyone has a fair shot',
                          style: theme.textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ],
              if (isTeamVsTeam) ...[
                Text('Choose your team', style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _TeamCard(
                        name: challenge['team_a_name'] ?? 'Team A',
                        selected: _selectedTeam == 'A',
                        onTap: () => setState(() => _selectedTeam = 'A'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _TeamCard(
                        name: challenge['team_b_name'] ?? 'Team B',
                        selected: _selectedTeam == 'B',
                        onTap: () => setState(() => _selectedTeam = 'B'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
              ],
              if (provider.error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Text(provider.error!, style: TextStyle(color: theme.colorScheme.error)),
                ),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton(
                  onPressed: (isTeamVsTeam && _selectedTeam == null) || provider.isLoading ? null : _join,
                  child: provider.isLoading
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Text('Join Challenge'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TeamCard extends StatelessWidget {
  final String name;
  final bool selected;
  final VoidCallback onTap;

  const _TeamCard({required this.name, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
        decoration: BoxDecoration(
          color: selected ? theme.colorScheme.primaryContainer : theme.colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? theme.colorScheme.primary : Colors.transparent,
            width: 2,
          ),
        ),
        child: Column(
          children: [
            Icon(
              selected ? Icons.check_circle : Icons.circle_outlined,
              color: selected ? theme.colorScheme.primary : Colors.grey,
            ),
            const SizedBox(height: 8),
            Text(name, textAlign: TextAlign.center, style: theme.textTheme.titleSmall),
          ],
        ),
      ),
    );
  }
}