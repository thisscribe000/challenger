import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/challenge_provider.dart';

class CreateChallengeScreen extends StatefulWidget {
  const CreateChallengeScreen({super.key});

  @override
  State<CreateChallengeScreen> createState() => _CreateChallengeScreenState();
}

class _CreateChallengeScreenState extends State<CreateChallengeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _stakeDescController = TextEditingController();
  final _stakeAmountController = TextEditingController();
  final _teamAController = TextEditingController(text: 'Team A');
  final _teamBController = TextEditingController(text: 'Team B');

  Duration _duration = const Duration(days: 7);
  String _scoring = 'score';
  bool _proofRequired = false;
  bool _peerApprovalRequired = false;
  bool _handicapEnabled = false;
  bool _hasStake = false;

  static const _durationOptions = [
    (label: '1 day', value: Duration(days: 1)),
    (label: '3 days', value: Duration(days: 3)),
    (label: '7 days', value: Duration(days: 7)),
    (label: '14 days', value: Duration(days: 14)),
    (label: '30 days', value: Duration(days: 30)),
  ];

  static const _scoringOptions = [
    (label: 'Score', value: 'score', desc: 'Most points wins'),
    (label: 'Streak', value: 'streak', desc: 'Longest consecutive days'),
    (label: 'Least Wins', value: 'least_wins', desc: 'Fewest is best'),
    (label: 'Team vs Team', value: 'team_vs_team', desc: 'Two teams compete'),
  ];

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<ChallengeProvider>();
    final challengeId = await provider.createChallenge(
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim().isEmpty ? null : _descriptionController.text.trim(),
      duration: _duration,
      scoring: _scoring,
      proofRequired: _proofRequired,
      peerApprovalRequired: _peerApprovalRequired,
      stakeDescription: _hasStake ? _stakeDescController.text.trim() : null,
      stakeAmount: _hasStake ? double.tryParse(_stakeAmountController.text) : null,
      handicapEnabled: _handicapEnabled,
      teamAName: _scoring == 'team_vs_team' ? _teamAController.text.trim() : null,
      teamBName: _scoring == 'team_vs_team' ? _teamBController.text.trim() : null,
    );

    if (challengeId != null && mounted) {
      Navigator.pop(context, challengeId);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _stakeDescController.dispose();
    _stakeAmountController.dispose();
    _teamAController.dispose();
    _teamBController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('New Challenge')),
      body: Consumer<ChallengeProvider>(
        builder: (_, provider, _) => Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Challenge name', prefixIcon: Icon(Icons.emoji_events_outlined)),
                validator: (v) => (v?.trim().length ?? 0) >= 3 ? null : 'Min 3 characters',
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(labelText: 'Description (optional)', prefixIcon: Icon(Icons.description_outlined)),
                maxLines: 3,
              ),
              const SizedBox(height: 24),
              Text('Duration', style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              SegmentedButton<Duration>(
                segments: _durationOptions.map((o) => ButtonSegment(value: o.value, label: Text(o.label))).toList(),
                selected: {_duration},
                onSelectionChanged: (s) => setState(() => _duration = s.first),
              ),
              const SizedBox(height: 24),
              Text('Scoring', style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              RadioGroup<String>(
                groupValue: _scoring,
                onChanged: (v) { if (v != null) setState(() => _scoring = v); },
                child: Column(
                  children: _scoringOptions.map((o) => RadioListTile<String>(
                    title: Text(o.label),
                    subtitle: Text(o.desc, style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey[400])),
                    value: o.value,
                  )).toList(),
                ),
              ),
              const SizedBox(height: 24),
              SwitchListTile(
                title: const Text('Proof required'),
                subtitle: Text('Participants must upload photo proof', style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey[400])),
                value: _proofRequired,
                onChanged: (v) => setState(() => _proofRequired = v),
              ),
              SwitchListTile(
                title: const Text('Peer approval required'),
                subtitle: Text('Entries need approval from others', style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey[400])),
                value: _peerApprovalRequired,
                onChanged: (v) => setState(() => _peerApprovalRequired = v),
              ),
              SwitchListTile(
                title: const Text('Handicap mode'),
                subtitle: Text('Give weaker players a head start', style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey[400])),
                value: _handicapEnabled,
                onChanged: (v) => setState(() => _handicapEnabled = v),
              ),
              if (_scoring == 'team_vs_team') ...[
                const SizedBox(height: 16),
                Text('Team Names', style: theme.textTheme.titleSmall),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(child: TextFormField(
                      controller: _teamAController,
                      decoration: const InputDecoration(labelText: 'Team A'),
                    )),
                    const SizedBox(width: 12),
                    Expanded(child: TextFormField(
                      controller: _teamBController,
                      decoration: const InputDecoration(labelText: 'Team B'),
                    )),
                  ],
                ),
              ],
              const SizedBox(height: 24),
              SwitchListTile(
                title: const Text('Add a stake'),
                subtitle: Text('Optional wager between participants', style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey[400])),
                value: _hasStake,
                onChanged: (v) => setState(() => _hasStake = v),
              ),
              if (_hasStake) ...[
                const SizedBox(height: 8),
                TextFormField(
                  controller: _stakeDescController,
                  decoration: const InputDecoration(labelText: 'What\'s at stake?', prefixIcon: Icon(Icons.monetization_on_outlined)),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _stakeAmountController,
                  decoration: const InputDecoration(labelText: 'Amount (optional)', prefixIcon: Icon(Icons.attach_money)),
                  keyboardType: TextInputType.number,
                ),
              ],
              const SizedBox(height: 32),
              if (provider.error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Text(provider.error!, style: TextStyle(color: theme.colorScheme.error)),
                ),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton(
                  onPressed: provider.isLoading ? null : _submit,
                  child: provider.isLoading
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Text('Create Challenge'),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}