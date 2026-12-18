import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import '../../providers/habit_provider.dart';
import '../../providers/user_provider.dart';
import '../../providers/challenge_provider.dart';
import '../../models/habit_model.dart';
import '../../core/constants/app_constants.dart';

class AddEditHabitScreen extends StatefulWidget {
  final String? habitId;
  const AddEditHabitScreen({super.key, this.habitId});

  @override
  State<AddEditHabitScreen> createState() => _AddEditHabitScreenState();
}

class _AddEditHabitScreenState extends State<AddEditHabitScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _targetCtrl = TextEditingController(text: '1');

  String _selectedEmoji = '🌱';
  String _selectedColorHex = '1B4332';
  HabitType _habitType = HabitType.yesNo;
  HabitFrequency _frequency = HabitFrequency.daily;
  List<int> _selectedDays = [1, 2, 3, 4, 5, 6, 7];
  String _unit = 'times';
  DateTime _startDate = DateTime.now();
  DateTime? _endDate;
  bool _hasReminder = false;
  TimeOfDay _reminderTime = const TimeOfDay(hour: 9, minute: 0);
  List<String> _linkedChallengeIds = [];
  bool _isEditing = false;
  HabitModel? _existingHabit;

  final List<String> _colors = [
    '1B4332', '2D6A4F', '7D9B76', '795548', 'C4867B',
    '3E6B89', '6B4E9B', 'D4A853', '9B111E', '2D3436',
    '16A085', '5D6D7E',
  ];

  @override
  void initState() {
    super.initState();
    if (widget.habitId != null) {
      _isEditing = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _loadExisting());
    }
  }

  void _loadExisting() {
    final habit = context.read<HabitProvider>().getHabitById(widget.habitId!);
    if (habit == null) return;
    _existingHabit = habit;
    setState(() {
      _nameCtrl.text = habit.name;
      _selectedEmoji = habit.emoji;
      _selectedColorHex = habit.colorHex.replaceAll('#', '');
      _habitType = habit.type;
      _frequency = habit.frequency;
      _selectedDays = List.from(habit.selectedDays);
      _targetCtrl.text = habit.target.toStringAsFixed(0);
      _unit = AppConstants.habitUnits.contains(habit.unit)
          ? habit.unit
          : AppConstants.habitUnits.first;
      _startDate = habit.startDate;
      _endDate = habit.endDate;
      _linkedChallengeIds = List.from(habit.linkedChallengeIds);
      if (habit.reminderTime != null) {
        _hasReminder = true;
        final parts = habit.reminderTime!.split(':');
        if (parts.length == 2) {
          _reminderTime = TimeOfDay(
            hour: int.tryParse(parts[0]) ?? 9,
            minute: int.tryParse(parts[1]) ?? 0,
          );
        }
      }
    });
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _targetCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final habit = _existingHabit ??
        HabitModel(
          id: const Uuid().v4(),
          name: '',
          startDate: _startDate,
        );
    habit
      ..name = _nameCtrl.text.trim()
      ..emoji = _selectedEmoji
      ..colorHex = _selectedColorHex
      ..type = _habitType
      ..target = _habitType == HabitType.yesNo
          ? 1.0
          : (double.tryParse(_targetCtrl.text) ?? 1.0)
      ..unit = _unit
      ..frequency = _frequency
      ..selectedDays = _selectedDays
      ..startDate = _startDate
      ..endDate = _endDate
      ..linkedChallengeIds = _linkedChallengeIds
      ..reminderTime = _hasReminder
          ? '${_reminderTime.hour.toString().padLeft(2, '0')}:${_reminderTime.minute.toString().padLeft(2, '0')}'
          : null;

    final provider = context.read<HabitProvider>();
    if (_isEditing) {
      await provider.updateHabit(habit);
    } else {
      await provider.addHabit(habit);
      await context.read<UserProvider>().incrementHabitsCreated();
    }

    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final challenges = context.watch<ChallengeProvider>().activeChallenges;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Habit' : 'New Habit'),
        actions: [
          TextButton(
            onPressed: _save,
            child: Text(
              'Save',
              style: TextStyle(
                color: colorScheme.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  GestureDetector(
                    onTap: _pickEmoji,
                    child: Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: Color(int.parse('0xFF$_selectedColorHex'))
                            .withOpacity(0.12),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: Color(int.parse('0xFF$_selectedColorHex'))
                              .withOpacity(0.4),
                        ),
                      ),
                      child: Center(
                        child: Text(_selectedEmoji,
                            style: const TextStyle(fontSize: 32)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Pick Color',
                            style: Theme.of(context).textTheme.labelLarge),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _colors.map((hex) {
                            final c = Color(int.parse('0xFF$hex'));
                            final selected = hex == _selectedColorHex;
                            return GestureDetector(
                              onTap: () =>
                                  setState(() => _selectedColorHex = hex),
                              child: Container(
                                width: 28,
                                height: 28,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: c,
                                  border: selected
                                      ? Border.all(
                                          color: colorScheme.onSurface,
                                          width: 2)
                                      : null,
                                ),
                                child: selected
                                    ? const Icon(Icons.check_rounded,
                                        size: 14, color: Colors.white)
                                    : null,
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Habit Name',
                  hintText: 'e.g. Drink water, Read 20 pages, Coding...',
                ),
                textCapitalization: TextCapitalization.sentences,
                validator: (v) => (v?.trim().isEmpty ?? true)
                    ? 'Please enter a habit name'
                    : null,
              ),
              const SizedBox(height: 16),

              Text('Habit Format',
                  style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: HabitType.values.map((type) {
                  const labels = {
                    HabitType.yesNo: 'Yes / No',
                    HabitType.numeric: 'Numeric Goal',
                    HabitType.timeBased: 'Time-Based',
                    HabitType.countBased: 'Count-Based',
                  };
                  return ChoiceChip(
                    label: Text(labels[type] ?? type.name),
                    selected: _habitType == type,
                    onSelected: (_) => setState(() => _habitType = type),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),

              if (_habitType != HabitType.yesNo) ...[
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: TextFormField(
                        controller: _targetCtrl,
                        decoration:
                            const InputDecoration(labelText: 'Daily Target'),
                        keyboardType: TextInputType.number,
                        validator: (v) => (double.tryParse(v ?? '') == null)
                            ? 'Enter a number'
                            : null,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 3,
                      child: DropdownButtonFormField<String>(
                        value: _unit,
                        decoration: const InputDecoration(labelText: 'Unit'),
                        items: AppConstants.habitUnits
                            .map((u) =>
                                DropdownMenuItem(value: u, child: Text(u)))
                            .toList(),
                        onChanged: (v) => setState(() => _unit = v!),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
              ],

              Text('Frequency', style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  ChoiceChip(
                    label: const Text('Daily'),
                    selected: _frequency == HabitFrequency.daily,
                    onSelected: (_) =>
                        setState(() => _frequency = HabitFrequency.daily),
                  ),
                  ChoiceChip(
                    label: const Text('Weekdays'),
                    selected: _frequency == HabitFrequency.weekdays,
                    onSelected: (_) =>
                        setState(() => _frequency = HabitFrequency.weekdays),
                  ),
                  ChoiceChip(
                    label: const Text('Custom Days'),
                    selected: _frequency == HabitFrequency.custom,
                    onSelected: (_) =>
                        setState(() => _frequency = HabitFrequency.custom),
                  ),
                ],
              ),

              if (_frequency == HabitFrequency.custom) ...[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 6,
                  children: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']
                      .asMap()
                      .entries
                      .map((e) {
                    final day = e.key + 1;
                    final label = e.value;
                    final selected = _selectedDays.contains(day);
                    return FilterChip(
                      label: Text(label, style: const TextStyle(fontSize: 12)),
                      selected: selected,
                      onSelected: (sel) => setState(() {
                        sel ? _selectedDays.add(day) : _selectedDays.remove(day);
                      }),
                    );
                  }).toList(),
                ),
              ],

              const SizedBox(height: 16),

              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('Start Date',
                    style: Theme.of(context).textTheme.labelLarge),
                subtitle: Text(
                    '${_startDate.day}/${_startDate.month}/${_startDate.year}'),
                trailing: const Icon(Icons.calendar_today_outlined, size: 18),
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: _startDate,
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2035),
                  );
                  if (date != null) setState(() => _startDate = date);
                },
              ),

              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('Optional End Date',
                    style: Theme.of(context).textTheme.labelLarge),
                value: _endDate != null,
                onChanged: (v) async {
                  if (v) {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: _startDate.add(const Duration(days: 30)),
                      firstDate: _startDate,
                      lastDate: DateTime(2035),
                    );
                    setState(() => _endDate = date);
                  } else {
                    setState(() => _endDate = null);
                  }
                },
              ),
              if (_endDate != null)
                Text(
                  'Ends: ${_endDate!.day}/${_endDate!.month}/${_endDate!.year}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),

              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('Daily Reminder',
                    style: Theme.of(context).textTheme.labelLarge),
                value: _hasReminder,
                onChanged: (v) => setState(() => _hasReminder = v),
              ),
              if (_hasReminder)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text('Reminder Time',
                      style: Theme.of(context).textTheme.bodyMedium),
                  trailing: Text(
                    _reminderTime.format(context),
                    style: TextStyle(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  onTap: () async {
                    final t = await showTimePicker(
                        context: context, initialTime: _reminderTime);
                    if (t != null) setState(() => _reminderTime = t);
                  },
                ),

              if (challenges.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text('Link to Challenge (prevents duplicate XP)',
                    style: Theme.of(context).textTheme.labelLarge),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: challenges.map((c) {
                    final linked = _linkedChallengeIds.contains(c.id);
                    return FilterChip(
                      label: Text('${c.emoji} ${c.name}'),
                      selected: linked,
                      onSelected: (sel) => setState(() {
                        sel
                            ? _linkedChallengeIds.add(c.id)
                            : _linkedChallengeIds.remove(c.id);
                      }),
                    );
                  }).toList(),
                ),
              ],

              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _save,
                  child: Text(_isEditing ? 'Update Habit' : 'Create Habit'),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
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
          crossAxisCount: 7,
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
        ),
        itemCount: AppConstants.habitEmojis.length,
        itemBuilder: (_, i) {
          final emoji = AppConstants.habitEmojis[i];
          return GestureDetector(
            onTap: () {
              setState(() => _selectedEmoji = emoji);
              Navigator.pop(context);
            },
            child: Container(
              decoration: BoxDecoration(
                color: emoji == _selectedEmoji
                    ? Theme.of(context).colorScheme.primary.withOpacity(0.15)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                  child: Text(emoji, style: const TextStyle(fontSize: 24))),
            ),
          );
        },
      ),
    );
  }
}
