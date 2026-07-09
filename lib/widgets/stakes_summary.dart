import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/challenge_provider.dart';

class StakesSummary extends StatelessWidget {
  const StakesSummary({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Consumer<ChallengeProvider>(
      builder: (_, provider, _) {
        final stakes = provider.stakes;
        if (stakes.isEmpty) {
          return Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text('No stakes yet', style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey[500])),
            ),
          );
        }

        final userId = context.read<AuthProvider>().user?.id;
        double totalOwed = 0, totalReceivable = 0;
        int unsettledCount = 0;

        for (final s in stakes) {
          if (s['settled'] == true) continue;
          unsettledCount++;
          final amount = (s['amount'] as num?)?.toDouble() ?? 0;
          if (s['from_user_id'] == userId) {
            totalOwed += amount;
          } else {
            totalReceivable += amount;
          }
        }

        return Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.red.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        Text('You Owe', style: theme.textTheme.bodySmall?.copyWith(color: Colors.red[300])),
                        const SizedBox(height: 4),
                        Text(totalOwed.toStringAsFixed(0), style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold, color: Colors.red[300])),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.green.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        Text('Owed to You', style: theme.textTheme.bodySmall?.copyWith(color: Colors.green[300])),
                        const SizedBox(height: 4),
                        Text(totalReceivable.toStringAsFixed(0), style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold, color: Colors.green[300])),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            if (unsettledCount > 0) ...[
              const SizedBox(height: 16),
              Text('$unsettledCount unsettled stake${unsettledCount > 1 ? 's' : ''}', style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey[500])),
            ],
            const SizedBox(height: 8),
            ...stakes.where((s) => s['settled'] != true).take(5).map((s) {
              final fromUser = s['from_user'] as Map<String, dynamic>?;
              final toUser = s['to_user'] as Map<String, dynamic>?;
              final amount = (s['amount'] as num?)?.toDouble() ?? 0;
              final isOwed = s['from_user_id'] == userId;
              final otherName = isOwed
                  ? (toUser?['display_name'] ?? toUser?['username'] ?? 'Unknown')
                  : (fromUser?['display_name'] ?? fromUser?['username'] ?? 'Unknown');

              return ListTile(
                dense: true,
                leading: Icon(isOwed ? Icons.arrow_upward : Icons.arrow_downward, color: isOwed ? Colors.red[300] : Colors.green[300], size: 20),
                title: Text('${isOwed ? "To" : "From"} $otherName', style: theme.textTheme.bodyMedium),
                trailing: Text(amount.toStringAsFixed(0), style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
              );
            }),
          ],
        );
      },
    );
  }
}