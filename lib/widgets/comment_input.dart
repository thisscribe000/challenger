import 'package:flutter/material.dart';
import '../services/challenge_service.dart';

class CommentInput extends StatefulWidget {
  final String activityEventId;
  final VoidCallback onCommentAdded;

  const CommentInput({super.key, required this.activityEventId, required this.onCommentAdded});

  @override
  State<CommentInput> createState() => _CommentInputState();
}

class _CommentInputState extends State<CommentInput> {
  final _controller = TextEditingController();
  final _service = ChallengeService();
  bool _loading = false;

  static const _reactions = [
    (emoji: '🔥', key: 'fire'),
    (emoji: '😂', key: 'laugh'),
    (emoji: '💀', key: 'skull'),
    (emoji: '👏', key: 'clap'),
  ];

  Future<void> _addComment() async {
    if (_controller.text.trim().isEmpty) return;
    setState(() => _loading = true);
    await _service.addComment(
      activityEventId: widget.activityEventId,
      content: _controller.text.trim(),
    );
    _controller.clear();
    setState(() => _loading = false);
    widget.onCommentAdded();
  }

  Future<void> _addReaction(String key) async {
    await _service.addComment(
      activityEventId: widget.activityEventId,
      content: '',
      reaction: key,
    );
    widget.onCommentAdded();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: _reactions.map((r) => Padding(
            padding: const EdgeInsets.only(right: 4),
            child: InkWell(
              onTap: () => _addReaction(r.key),
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(r.emoji, style: const TextStyle(fontSize: 18)),
              ),
            ),
          )).toList(),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                decoration: const InputDecoration(
                  hintText: 'Add a comment...',
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  border: OutlineInputBorder(),
                ),
                maxLines: 1,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _addComment(),
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              icon: _loading
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.send, size: 20),
              onPressed: _loading ? null : _addComment,
            ),
          ],
        ),
      ],
    );
  }
}