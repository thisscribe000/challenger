import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/challenge_provider.dart';
import '../services/storage_service.dart';

class EntryDialog extends StatefulWidget {
  final String participantId;
  final String challengeId;
  final bool proofRequired;
  final bool peerApprovalRequired;

  const EntryDialog({
    super.key,
    required this.participantId,
    required this.challengeId,
    this.proofRequired = false,
    this.peerApprovalRequired = false,
  });

  @override
  State<EntryDialog> createState() => _EntryDialogState();
}

class _EntryDialogState extends State<EntryDialog> {
  final _noteController = TextEditingController();
  double _value = 1;
  bool _useCustomValue = false;
  bool _loading = false;
  File? _proofPhoto;

  Future<void> _pickPhoto() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.gallery, maxWidth: 1024, maxHeight: 1024);
    if (image != null) {
      setState(() => _proofPhoto = File(image.path));
    }
  }

  Future<void> _takePhoto() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.camera, maxWidth: 1024, maxHeight: 1024);
    if (image != null) {
      setState(() => _proofPhoto = File(image.path));
    }
  }

  Future<void> _submit() async {
    if (widget.proofRequired && _proofPhoto == null) return;

    setState(() => _loading = true);

    final provider = context.read<ChallengeProvider>();
    final userId = context.read<AuthProvider>().user?.id;

    try {
      if (widget.proofRequired && _proofPhoto != null && userId != null) {
        final tempEventId = '${DateTime.now().millisecondsSinceEpoch}';
        final photoUrl = await StorageService().uploadPhoto(
          file: _proofPhoto!,
          userId: userId,
          eventId: tempEventId,
        );

        await provider.logEntryWithProof(
          challengeId: widget.challengeId,
          participantId: widget.participantId,
          value: _value,
          note: _noteController.text.trim().isEmpty ? null : _noteController.text.trim(),
          photoUrl: photoUrl,
        );
      } else {
        await provider.logEntry(
          challengeId: widget.challengeId,
          participantId: widget.participantId,
          value: _value,
          note: _noteController.text.trim().isEmpty ? null : _noteController.text.trim(),
        );
      }

      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        setState(() => _loading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to log entry: $e')),
        );
      }
    }
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 24, right: 24, top: 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40, height: 4,
              decoration: BoxDecoration(color: Colors.grey[600], borderRadius: BorderRadius.circular(2)),
            ),
          ),
          const SizedBox(height: 16),
          Text('Log Entry', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.remove_circle_outline),
                onPressed: _useCustomValue || _value <= 1 ? null : () => setState(() => _value--),
              ),
              GestureDetector(
                onTap: () => setState(() => _useCustomValue = !_useCustomValue),
                child: _useCustomValue
                    ? SizedBox(
                        width: 80,
                        child: TextField(
                          keyboardType: TextInputType.number,
                          textAlign: TextAlign.center,
                          decoration: const InputDecoration(labelText: 'Value'),
                          onChanged: (v) => setState(() => _value = double.tryParse(v) ?? 1),
                        ),
                      )
                    : Container(
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text('+${_value.toInt()}', style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
                      ),
              ),
              IconButton(
                icon: const Icon(Icons.add_circle_outline),
                onPressed: _useCustomValue ? null : () => setState(() => _value++),
              ),
            ],
          ),
          if (_useCustomValue)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Center(child: Text('Tap value to toggle custom', style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey[500]))),
            ),
          const SizedBox(height: 24),
          TextFormField(
            controller: _noteController,
            decoration: const InputDecoration(labelText: 'Note (optional)', prefixIcon: Icon(Icons.text_fields)),
            maxLines: 2,
          ),
          if (widget.proofRequired) ...[
            const SizedBox(height: 16),
            Text('Proof Photo', style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            if (_proofPhoto != null)
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.file(_proofPhoto!, height: 160, width: double.infinity, fit: BoxFit.cover),
                  ),
                  Positioned(
                    top: 8, right: 8,
                    child: CircleAvatar(
                      backgroundColor: Colors.black54,
                      radius: 16,
                      child: IconButton(
                        iconSize: 16,
                        icon: const Icon(Icons.close, color: Colors.white),
                        onPressed: () => setState(() => _proofPhoto = null),
                      ),
                    ),
                  ),
                ],
              )
            else
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _pickPhoto,
                      icon: const Icon(Icons.photo_library_outlined),
                      label: const Text('Gallery'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _takePhoto,
                      icon: const Icon(Icons.camera_alt_outlined),
                      label: const Text('Camera'),
                    ),
                  ),
                ],
              ),
          ],
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: FilledButton(
              onPressed: _loading ? null : _submit,
              child: _loading
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('Log Entry'),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}