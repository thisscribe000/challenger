import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/notification_provider.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NotificationProvider>().loadNotifications();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Consumer<NotificationProvider>(
      builder: (_, provider, _) => Scaffold(
        appBar: AppBar(
          title: const Text('Notifications'),
          actions: [
            if (provider.unreadCount > 0)
              TextButton(
                onPressed: () => provider.markAllAsRead(),
                child: const Text('Mark all read'),
              ),
          ],
        ),
        body: provider.isLoading
            ? const Center(child: CircularProgressIndicator())
            : provider.notifications.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.notifications_none, size: 48, color: Colors.grey[600]),
                        const SizedBox(height: 12),
                        Text('No notifications yet', style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey[500])),
                      ],
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: provider.notifications.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final n = provider.notifications[index];
                      final isRead = n['read'] == true;
                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor: isRead ? theme.colorScheme.surfaceContainerHighest : theme.colorScheme.primaryContainer,
                          radius: 20,
                          child: Icon(_iconForType(n['type'] as String? ?? ''), size: 20, color: isRead ? Colors.grey : null),
                        ),
                        title: Text(n['title'] ?? '', style: TextStyle(fontWeight: isRead ? FontWeight.normal : FontWeight.bold)),
                        subtitle: n['body'] != null ? Text(n['body']!, maxLines: 2, overflow: TextOverflow.ellipsis) : null,
                        trailing: !isRead
                            ? Container(width: 8, height: 8, decoration: BoxDecoration(color: theme.colorScheme.primary, shape: BoxShape.circle))
                            : null,
                        onTap: () => provider.markAsRead(n['id']),
                      );
                    },
                  ),
      ),
    );
  }

  IconData _iconForType(String type) {
    switch (type) {
      case 'entry_logged': return Icons.add_circle_outline;
      case 'rank_overtake': return Icons.trending_up;
      case 'deadline_approaching': return Icons.access_time;
      case 'challenge_invite': return Icons.person_add_outlined;
      case 'challenge_resolved': return Icons.emoji_events;
      case 'entry_pending_approval': return Icons.rate_review_outlined;
      case 'badge_earned': return Icons.military_tech;
      case 'custom_badge_awarded': return Icons.star;
      case 'comment_added': return Icons.chat_bubble_outline;
      default: return Icons.notifications_outlined;
    }
  }
}