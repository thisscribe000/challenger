import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/notification_provider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _pushEnabled = true;
  bool _saving = false;

  Future<void> _togglePush(bool value) async {
    setState(() {
      _pushEnabled = value;
      _saving = true;
    });

    if (value) {
      await context.read<NotificationProvider>().requestPermission();
    }

    setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text('Settings', style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 24),
        ListTile(
          leading: const Icon(Icons.notifications_outlined),
          title: const Text('Push Notifications'),
          subtitle: Text(_saving ? 'Updating...' : 'Get notified about challenges and activity', style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey[400])),
          trailing: Switch(value: _pushEnabled, onChanged: _saving ? null : _togglePush),
        ),
        const Divider(),
        ListTile(
          leading: const Icon(Icons.logout),
          title: const Text('Sign Out'),
          onTap: () => context.read<AuthProvider>().signOut(),
        ),
      ],
    );
  }
}