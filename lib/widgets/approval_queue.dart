import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/challenge_provider.dart';

class ApprovalQueue extends StatelessWidget {
  const ApprovalQueue({super.key});

  void _approve(BuildContext context, String approvalId) {
    context.read<ChallengeProvider>().submitApproval(
      approvalId: approvalId,
      status: 'approved',
    );
  }

  Future<void> _reject(BuildContext context, String approvalId) async {
    final reason = await showDialog<String>(
      context: context,
      builder: (ctx) => _RejectDialog(),
    );
    if (reason != null && context.mounted) {
      context.read<ChallengeProvider>().submitApproval(
        approvalId: approvalId,
        status: 'rejected',
        reason: reason.isEmpty ? null : reason,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Consumer<ChallengeProvider>(
      builder: (_, provider, _) {
        final approvals = provider.pendingApprovals;

        if (approvals.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.check_circle_outline, size: 48, color: Colors.grey[600]),
                const SizedBox(height: 12),
                Text('No pending approvals', style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey[500])),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: approvals.length,
          itemBuilder: (context, index) {
            final approval = approvals[index];
            final event = approval['activity_events'] as Map<String, dynamic>?;
            final participant = event?['challenge_participants'] as Map<String, dynamic>?;
            final user = participant?['users'] as Map<String, dynamic>?;
            final username = user?['display_name'] ?? user?['username'] ?? 'Someone';
            final value = (event?['value'] as num?)?.toDouble() ?? 0;
            final note = event?['note'] as String?;

            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: theme.colorScheme.primaryContainer,
                          child: Text('+${value.toInt()}', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: theme.colorScheme.onPrimaryContainer)),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('$username logged ${value.toInt()}', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
                              if (note != null) Text(note, style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey[400])),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _reject(context, approval['id']),
                            icon: const Icon(Icons.close, size: 18),
                            label: const Text('Reject'),
                            style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: () => _approve(context, approval['id']),
                            icon: const Icon(Icons.check, size: 18),
                            label: const Text('Approve'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _RejectDialog extends StatefulWidget {
  @override
  State<_RejectDialog> createState() => _RejectDialogState();
}

class _RejectDialogState extends State<_RejectDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Reject Entry'),
      content: TextField(
        controller: _controller,
        decoration: const InputDecoration(
          labelText: 'Reason (optional)',
          hintText: 'Why are you rejecting this?',
        ),
        maxLines: 3,
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(onPressed: () => Navigator.pop(context, _controller.text), child: const Text('Reject')),
      ],
    );
  }
}