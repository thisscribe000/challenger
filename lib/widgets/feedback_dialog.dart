import 'package:flutter/material.dart';

class FeedbackDialog extends StatefulWidget {
  final String challengeId;
  final Future<void> Function(String reaction, String? comment) onSubmit;

  const FeedbackDialog({super.key, required this.challengeId, required this.onSubmit});

  @override
  State<FeedbackDialog> createState() => _FeedbackDialogState();
}

class _FeedbackDialogState extends State<FeedbackDialog> {
  String? _selectedReaction;
  final _commentController = TextEditingController();
  bool _submitted = false;

  void _submit() async {
    if (_selectedReaction == null) return;
    setState(() => _submitted = true);
    await widget.onSubmit(
      _selectedReaction!,
      _commentController.text.trim().isEmpty ? null : _commentController.text.trim(),
    );
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (_submitted) {
      return Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.favorite, size: 48, color: Colors.pink[300]),
            const SizedBox(height: 16),
            Text('Thanks for your feedback!', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('It helps make Challo better.', style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey[400])),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(child: Text('How was this challenge?', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold))),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _ReactionButton(emoji: '👍', label: 'Fun', selected: _selectedReaction == 'fun', onTap: () => setState(() => _selectedReaction = 'fun')),
              _ReactionButton(emoji: '😐', label: 'Meh', selected: _selectedReaction == 'meh', onTap: () => setState(() => _selectedReaction = 'meh')),
              _ReactionButton(emoji: '👎', label: 'Confusing', selected: _selectedReaction == 'confusing', onTap: () => setState(() => _selectedReaction = 'confusing')),
            ],
          ),
          if (_selectedReaction != null) ...[
            const SizedBox(height: 24),
            TextField(
              controller: _commentController,
              decoration: InputDecoration(
                labelText: _selectedReaction == 'fun'
                    ? 'What was the best part?'
                    : 'What would\'ve made this better?',
                hintText: 'Share your thoughts...',
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: FilledButton(onPressed: _submit, child: const Text('Send Feedback')),
            ),
          ],
        ],
      ),
    );
  }
}

class _ReactionButton extends StatelessWidget {
  final String emoji;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ReactionButton({required this.emoji, required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
        decoration: BoxDecoration(
          color: selected ? theme.colorScheme.primaryContainer : theme.colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(16),
          border: selected ? Border.all(color: theme.colorScheme.primary, width: 2) : null,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 32)),
            const SizedBox(height: 8),
            Text(label, style: TextStyle(fontSize: 12, fontWeight: selected ? FontWeight.bold : FontWeight.normal)),
          ],
        ),
      ),
    );
  }
}