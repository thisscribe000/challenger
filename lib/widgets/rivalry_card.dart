import 'package:flutter/material.dart';

class RivalryCard extends StatelessWidget {
  final Map<String, dynamic> rivalry;
  final String currentUserId;

  const RivalryCard({super.key, required this.rivalry, required this.currentUserId});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final userA = rivalry['user_a'] as Map<String, dynamic>?;
    final userB = rivalry['user_b'] as Map<String, dynamic>?;
    final isUserAA = rivalry['user_a_id'] == currentUserId;

    final opponent = isUserAA ? userB : userA;
    final opponentName = opponent?['display_name'] ?? opponent?['username'] ?? 'Unknown';
    final myWins = (isUserAA ? rivalry['user_a_wins'] : rivalry['user_b_wins']) as int;
    final theirWins = (isUserAA ? rivalry['user_b_wins'] : rivalry['user_a_wins']) as int;
    final draws = (rivalry['draws'] as int);

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: theme.colorScheme.primaryContainer,
              child: Text(opponentName[0].toUpperCase(), style: TextStyle(fontWeight: FontWeight.bold, color: theme.colorScheme.onPrimaryContainer)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(opponentName, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Text('$myWins - $theirWins - $draws', style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey[400])),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: myWins > theirWins ? Colors.green.withValues(alpha: 0.15) : Colors.red.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                myWins > theirWins ? 'Winning' : myWins < theirWins ? 'Losing' : 'Tied',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: myWins > theirWins ? Colors.green : myWins < theirWins ? Colors.red : Colors.grey,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}