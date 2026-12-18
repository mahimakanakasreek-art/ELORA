import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../models/challenge_model.dart';
import '../../providers/challenge_provider.dart';
import '../../core/constants/app_constants.dart';

class AddEditChallengeScreen extends StatefulWidget {
  final String? challengeId;
  const AddEditChallengeScreen({super.key, this.challengeId});

  @override
  State<AddEditChallengeScreen> createState() => _AddEditChallengeScreenState();
}

class _AddEditChallengeScreenState extends State<AddEditChallengeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _targetCtrl = TextEditingController(text: '1');
  final _unitCtrl = TextEditingController(text: 'day');
  final _notesCtrl = TextEditingController();

  String _category = 'Self-improvement';
  String _frequency = 'daily';
  String _emoji = '🎯';
  String _colorHex = '1B4332';
  DateTime _startDate = DateTime.now();
  DateTime _endDate = DateTime.now().add(const Duration(days: 29));
  bool _isEditing = false;
  ChallengeModel? _existing;

  final List<String> _colors = [
    '1B4332', '2D6A4F', '7D9B76', '795548', '3E6B89', '6B4E9B', 'D4A853',
  ];

  @override
  void initState() {
    super.initState();
    if (widget.challengeId != null) {
      _isEditing = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final c =
            context.read<ChallengeProvider>().getById(widget.challengeId!);
        if (c == null) return;
        _existing = c;
        setState(() {
          _nameCtrl.text = c.name;
          _descCtrl.text = c.description;
          _targetCtrl.text = c.dailyTarget.toStringAsFixed(0);
          _unitCtrl.text = c.unit;
          _notesCtrl.text = c.notes;
          _category = AppConstants.challengeCategories.contains(c.category)
              ? c.category
              : AppConstants.challengeCategories.first;
          _frequency = c.frequency;
          _emoji = c.emoji;
          _colorHex = c.colorHex.replaceAll('#', '');
          _startDate = c.startDate;
          _endDate = c.endDate;
        });
      });
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    _targetCtrl.dispose();
    _unitCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final model = _existing ??
        ChallengeModel(
          id: const Uuid().v4(),
          name: _nameCtrl.text.trim(),
          startDate: _startDate,
          endDate: _endDate,
        );

    model
      ..name = _nameCtrl.text.trim()
      ..description = _descCtrl.text.trim()
      ..category = _category
      ..startDate = _startDate
      ..endDate = _endDate.isBefore(_startDate) ? _startDate : _endDate
      ..dailyTarget = double.tryParse(_targetCtrl.text.trim()) ?? 1.0
      ..unit = _unitCtrl.text.trim().isEmpty ? 'day' : _unitCtrl.text.trim()
      ..frequency = _frequency
      ..notes = _notesCtrl.text.trim()
      ..emoji = _emoji
      ..colorHex = _colorHex;

    final prov = context.read<ChallengeProvider>();
    if (_isEditing) {
      await prov.updateChallenge(model);
    } else {
      await prov.addChallenge(model);
    }
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Challenge' : 'Create Challenge'),
        actions: [
          TextButton(
            onPressed: _save,
            child: Text('Save',
                style: TextStyle(
                    color: colorScheme.primary, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              children: [
                GestureDetector(
                  onTap: _pickEmoji,
                  child: Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: Color(int.parse('0xFF$_colorHex'))
                          .withOpacity(0.14),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Center(
                        child:
                            Text(_emoji, style: const TextStyle(fontSize: 30))),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Wrap(
                    spacing: 8,
                    children: _colors.map((hex) {
                      final selected = hex == _colorHex;
                      return GestureDetector(
                        onTap: () => setState(() => _colorHex = hex),
                        child: Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Color(int.parse('0xFF$hex')),
                            border: selected
                                ? Border.all(
                                    color: colorScheme.onSurface, width: 2)
                                : null,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            TextFormField(
              controller: _nameCtrl,
              decoration: const InputDecoration(
                labelText: 'Challenge Name',
                hintText: 'e.g. 30-Day Morning Walk',
              ),
              validator: (v) =>
                  (v?.trim().isEmpty ?? true) ? 'Required' : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _descCtrl,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Description',
                hintText: 'What is your goal for this challenge?',
              ),
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              value: _category,
              decoration: const InputDecoration(labelText: 'Category'),
              items: AppConstants.challengeCategories
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (v) => setState(() => _category = v!),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _targetCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Daily Target'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _unitCtrl,
                    decoration: const InputDecoration(labelText: 'Unit'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text('Frequency', style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: ['daily', 'weekdays'].map((f) {
                return ChoiceChip(
                  label: Text(f == 'daily' ? 'Daily' : 'Weekdays'),
                  selected: _frequency == f,
                  onSelected: (_) => setState(() => _frequency = f),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Start Date'),
                    subtitle: Text(
                        '${_startDate.day}/${_startDate.month}/${_startDate.year}'),
                    onTap: () async {
                      final d = await showDatePicker(
                        context: context,
                        initialDate: _startDate,
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2035),
                      );
                      if (d != null) setState(() => _startDate = d);
                    },
                  ),
                ),
                Expanded(
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('End Date'),
                    subtitle: Text(
                        '${_endDate.day}/${_endDate.month}/${_endDate.year}'),
                    onTap: () async {
                      final d = await showDatePicker(
                        context: context,
                        initialDate:
                            _endDate.isBefore(_startDate) ? _startDate : _endDate,
                        firstDate: _startDate,
                        lastDate: DateTime(2035),
                      );
                      if (d != null) setState(() => _endDate = d);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _notesCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Personal Notes',
                hintText: 'Motivational reminders or rules...',
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _save,
              child:
                  Text(_isEditing ? 'Update Challenge' : 'Start Challenge'),
            ),
          ],
        ),
      ),
    );
  }

  void _pickEmoji() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7, mainAxisSpacing: 8, crossAxisSpacing: 8),
        itemCount: AppConstants.habitEmojis.length,
        itemBuilder: (_, i) {
          final e = AppConstants.habitEmojis[i];
          return GestureDetector(
            onTap: () {
              setState(() => _emoji = e);
              Navigator.pop(context);
            },
            child: Center(child: Text(e, style: const TextStyle(fontSize: 24))),
          );
        },
      ),
    );
  }
}
