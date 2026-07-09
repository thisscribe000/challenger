import 'package:flutter/material.dart';

class Leaderboard extends StatelessWidget {
  final List<Map<String, dynamic>> participants;
  final Map<String, dynamic> challenge;

  const Leaderboard({super.key, required this.participants, required this.challenge});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isTeamVsTeam = challenge['scoring'] == 'team_vs_team';

    if (participants.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.leaderboard, size: 48, color: Colors.grey[600]),
            const SizedBox(height: 12),
            Text('No participants yet', style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey[500])),
          ],
        ),
      );
    }

    if (isTeamVsTeam) {
      return _TeamLeaderboard(participants: participants, challenge: challenge);
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: participants.length,
      itemBuilder: (context, index) {
        final p = participants[index];
        final user = p['users'] as Map<String, dynamic>?;
        final score = (p['score'] as num?)?.toDouble() ?? 0;
        final username = user?['display_name'] ?? user?['username'] ?? 'Unknown';
        final isFirst = index == 0;

        return ListTile(
          leading: CircleAvatar(
            backgroundColor: isFirst ? Colors.amber : theme.colorScheme.surfaceContainerHighest,
            child: Text('${index + 1}', style: TextStyle(
              fontWeight: FontWeight.bold,
              color: isFirst ? Colors.black : Colors.white,
            )),
          ),
          title: Text(username, style: TextStyle(fontWeight: isFirst ? FontWeight.bold : FontWeight.normal)),
          trailing: Text(score.toStringAsFixed(0), style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
        );
      },
    );
  }
}

class _TeamLeaderboard extends StatelessWidget {
  final List<Map<String, dynamic>> participants;
  final Map<String, dynamic> challenge;

  const _TeamLeaderboard({required this.participants, required this.challenge});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final teamAName = challenge['team_a_name'] ?? 'Team A';
    final teamBName = challenge['team_b_name'] ?? 'Team B';

    double teamAScore = 0, teamBScore = 0;
    final teamAPlayers = <Map<String, dynamic>>[];
    final teamBPlayers = <Map<String, dynamic>>[];

    for (final p in participants) {
      final score = (p['score'] as num?)?.toDouble() ?? 0;
      if (p['team'] == 'A') {
        teamAScore += score;
        teamAPlayers.add(p);
      } else {
        teamBScore += score;
        teamBPlayers.add(p);
      }
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _TeamScoreCard(name: teamAName, score: teamAScore, isLeading: teamAScore >= teamBScore, color: Colors.blue),
        const SizedBox(height: 8),
        _TeamScoreCard(name: teamBName, score: teamBScore, isLeading: teamBScore >= teamAScore, color: Colors.red),
        const SizedBox(height: 24),
        Text('Players', style: theme.textTheme.titleSmall?.copyWith(color: Colors.grey[400])),
        const SizedBox(height: 8),
        ...teamAPlayers.map((p) => _playerTile(p, 'A')),
        ...teamBPlayers.map((p) => _playerTile(p, 'B')),
      ],
    );
  }

  Widget _playerTile(Map<String, dynamic> p, String team) {
    final user = p['users'] as Map<String, dynamic>?;
    final score = (p['score'] as num?)?.toDouble() ?? 0;
    final username = user?['display_name'] ?? user?['username'] ?? 'Unknown';
    return ListTile(
      dense: true,
            leading: Text(team, style: TextStyle(fontWeight: FontWeight.bold, color: team == 'A' ? Colors.blue : Colors.red)),
      title: Text(username),
      trailing: Text(score.toStringAsFixed(0)),
    );
  }
}

class _TeamScoreCard extends StatelessWidget {
  final String name;
  final double score;
  final bool isLeading;
  final Color color;

  const _TeamScoreCard({required this.name, required this.score, required this.isLeading, required this.color});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isLeading ? color.withValues(alpha: 0.15) : theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
        border: isLeading ? Border.all(color: color.withValues(alpha: 0.5)) : null,
      ),
      child: Row(
        children: [
          Icon(isLeading ? Icons.emoji_events : Icons.group, color: color),
          const SizedBox(width: 12),
          Expanded(
            child: Text(name, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          ),
          Text(score.toStringAsFixed(0), style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
