import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/challenge_provider.dart';
import '../widgets/rivalry_card.dart';
import '../widgets/stakes_summary.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = context.read<AuthProvider>();
      final userId = auth.user?.id;
      if (userId != null) {
        final provider = context.read<ChallengeProvider>();
        provider.loadUserBadges(userId);
        provider.loadRivalries(userId);
        provider.loadStakes(userId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final user = context.watch<AuthProvider>().user;
    final email = user?.email ?? 'unknown@email.com';
    final initials = email.isNotEmpty ? email[0].toUpperCase() : '?';

    final userId = user?.id ?? '';

    return Consumer<ChallengeProvider>(
      builder: (_, provider, _) {
        return ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 36,
                  backgroundColor: theme.colorScheme.primaryContainer,
                  child: Text(initials, style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: theme.colorScheme.onPrimaryContainer)),
                ),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(email, style: theme.textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text('${provider.userBadges.length} badges earned', style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey[500])),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 32),
            Text('Badges', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            if (provider.userBadges.isEmpty)
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text('Complete challenges to earn badges', style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey[500])),
                ),
              )
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: provider.userBadges.map((b) {
                  final globalBadge = b['global_badges'] as Map<String, dynamic>?;
                  final badgeName = globalBadge?['name'] ?? 'Custom Badge';
                  return Chip(
                    avatar: Icon(Icons.military_tech, size: 18, color: Colors.amber[600]),
                    label: Text(badgeName, style: const TextStyle(fontSize: 13)),
                    backgroundColor: Colors.amber.withValues(alpha: 0.1),
                    side: BorderSide(color: Colors.amber.withValues(alpha: 0.3)),
                  );
                }).toList(),
              ),
            const SizedBox(height: 32),
            Text('Rivalries', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            if (provider.rivalries.isEmpty)
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text('Compete to build rivalries', style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey[500])),
                ),
              )
            else
              ...provider.rivalries.map((r) => RivalryCard(rivalry: r, currentUserId: userId)),
            const SizedBox(height: 32),
            Text('Stakes', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            const StakesSummary(),
            const SizedBox(height: 32),
            Text('Activity', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text('Your challenge history will appear here', style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey[500])),
              ),
            ),
          ],
        );
      },
    );
  }
}