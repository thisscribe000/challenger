import 'package:flutter/material.dart';
import '../services/challenge_service.dart';
import 'comment_input.dart';

class ActivityFeed extends StatelessWidget {
  final List<Map<String, dynamic>> events;

  const ActivityFeed({super.key, required this.events});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (events.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.history, size: 48, color: Colors.grey[600]),
            const SizedBox(height: 12),
            Text('No activity yet', style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey[500])),
            const SizedBox(height: 4),
            Text('Tap + to log your first entry', style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey[600])),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: events.length,
      itemBuilder: (context, index) {
        final event = events[index];
        final participant = event['challenge_participants'] as Map<String, dynamic>?;
        final user = participant?['users'] as Map<String, dynamic>?;
        final username = user?['display_name'] ?? user?['username'] ?? 'Unknown';
        final type = event['type'] as String? ?? 'entry';
        final createdAt = event['created_at'] as String? ?? '';
        final time = _formatTime(createdAt);

        if (type == 'system') {
          return _SystemEventTile(note: event['note'] ?? '', time: time);
        }

        return _EntryTile(
          username: username,
          value: (event['value'] as num?)?.toDouble() ?? 0,
          note: event['note'] as String?,
          time: time,
          eventId: event['id'],
        );
      },
    );
  }

  String _formatTime(String iso) {
    try {
      final dt = DateTime.parse(iso);
      final now = DateTime.now();
      final diff = now.difference(dt);
      if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
      if (diff.inHours < 24) return '${diff.inHours}h ago';
      return '${diff.inDays}d ago';
    } catch (_) {
      return '';
    }
  }
}

class _EntryTile extends StatefulWidget {
  final String username;
  final double value;
  final String? note;
  final String time;
  final String eventId;

  const _EntryTile({required this.username, required this.value, required this.note, required this.time, required this.eventId});

  @override
  State<_EntryTile> createState() => _EntryTileState();
}

class _EntryTileState extends State<_EntryTile> {
  List<Map<String, dynamic>> _comments = [];
  bool _showComments = false;
  bool _loadingComments = false;

  Future<void> _loadComments() async {
    setState(() => _loadingComments = true);
    try {
      _comments = await ChallengeService().getComments(widget.eventId);
    } catch (_) {}
    setState(() => _loadingComments = false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ListTile(
          leading: CircleAvatar(
            backgroundColor: theme.colorScheme.primaryContainer,
            child: Text('+${widget.value.toInt()}', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: theme.colorScheme.onPrimaryContainer)),
          ),
          title: Text('${widget.username} logged ${widget.value.toInt()}'),
          subtitle: widget.note != null ? Text(widget.note!, style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey[500])) : null,
          trailing: Text(widget.time, style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey[600])),
          onTap: () {
            setState(() => _showComments = !_showComments);
            if (_showComments && _comments.isEmpty) _loadComments();
          },
        ),
        if (_showComments) ...[
          Padding(
            padding: const EdgeInsets.only(left: 72, right: 16, bottom: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_loadingComments)
                  const Padding(padding: EdgeInsets.all(8), child: SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)))
                else if (_comments.isNotEmpty)
                  ..._comments.map((c) {
                    final commentUser = c['users'] as Map<String, dynamic>?;
                    final commentName = commentUser?['display_name'] ?? commentUser?['username'] ?? 'Unknown';
                    final reaction = c['reaction'] as String?;
                    final content = c['content'] as String? ?? '';

                    if (reaction != null && content.isEmpty) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(commentName, style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600)),
                            const SizedBox(width: 4),
                            Text(_emojiForReaction(reaction), style: const TextStyle(fontSize: 18)),
                          ],
                        ),
                      );
                    }

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(commentName, style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600, color: theme.colorScheme.primary)),
                            const SizedBox(height: 2),
                            Text(content, style: theme.textTheme.bodySmall),
                          ],
                        ),
                      ),
                    );
                  }),
                CommentInput(
                  activityEventId: widget.eventId,
                  onCommentAdded: _loadComments,
                ),
              ],
            ),
          ),
        ],
        const Divider(height: 1),
      ],
    );
  }

  String _emojiForReaction(String key) {
    switch (key) {
      case 'fire': return '🔥';
      case 'laugh': return '😂';
      case 'skull': return '💀';
      case 'clap': return '👏';
      default: return key;
    }
  }
}

class _SystemEventTile extends StatelessWidget {
  final String note;
  final String time;

  const _SystemEventTile({required this.note, required this.time});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        ListTile(
          leading: Icon(Icons.info_outline, color: Colors.grey[500], size: 20),
          title: Text(note, style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey[400], fontStyle: FontStyle.italic)),
          trailing: Text(time, style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey[600])),
          dense: true,
        ),
        const Divider(height: 1),
      ],
    );
  }
}