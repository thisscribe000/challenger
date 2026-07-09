import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/checkpoint_banner.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _showCheckpoint = true;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final user = context.watch<AuthProvider>().user;
    final createdAtStr = user?.createdAt;
    final createdAt = createdAtStr is String ? DateTime.tryParse(createdAtStr) : createdAtStr as DateTime?;
    final isOverTwoWeeks = createdAt != null && DateTime.now().difference(createdAt).inDays >= 14;

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text('Welcome back!', style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        if (isOverTwoWeeks && _showCheckpoint)
          CheckpointBanner(onDismiss: () => setState(() => _showCheckpoint = false)),
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              Icon(Icons.emoji_events_outlined, size: 48, color: Colors.grey[600]),
              const SizedBox(height: 12),
              Text('Your challenges, activity, and stats will appear here.', style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey[400])),
            ],
          ),
        ),
      ],
    );
  }
}