import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/tracker_model.dart';
import '../../providers/tracker_provider.dart';
import '../../providers/habit_provider.dart';
import '../../providers/challenge_provider.dart';
import '../../providers/user_provider.dart';
import '../../core/constants/app_constants.dart';

class TrackerStudioScreen extends StatelessWidget {
  const TrackerStudioScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final trackerProv = context.watch<TrackerProvider>();
    final trackers = trackerProv.trackers;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Custom Tracker Studio'),
      ),
      body: trackers.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('🎛️', style: TextStyle(fontSize: 54)),
                    const SizedBox(height: 14),
                    Text('Build Your Own Trackers',
                        style: Theme.of(context).textTheme.headlineSmall,
                        textAlign: TextAlign.center),
                    const SizedBox(height: 8),
                    Text(
                      'Create Yes/No, Goal, Time, Count, Mood, or Journal trackers and connect them to habits or challenges without duplicate XP.',
                      style: Theme.of(context).textTheme.bodySmall,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 22),
                    ElevatedButton.icon(
                      onPressed: () => _openCreateEditor(context),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Create Tracker'),
                    ),
                  ],
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
              itemCount: trackers.length,
              itemBuilder: (ctx, i) {
                final t = trackers[i];
                final todayVal = t.getEntry(DateTime.now());
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: t.color.withOpacity(0.14),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Center(
                                child: Text(t.emoji,
                                    style: const TextStyle(fontSize: 22)),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(t.name,
                                      style: GoogleFonts.raleway(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700)),
                                  Text(
                                    '${t.typeLabel} • ${t.frequency}${t.linkedHabitIds.isNotEmpty || t.linkedChallengeIds.isNotEmpty ? ' • Linked' : ''}',
                                    style:
                                        Theme.of(context).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.history_rounded, size: 20),
                              onPressed: () => _showHistorySheet(context, t),
                            ),
                            IconButton(
                              icon: const Icon(Icons.edit_outlined, size: 20),
                              onPressed: () =>
                                  _openCreateEditor(context, existing: t),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline,
                                  size: 20, color: Colors.red),
                              onPressed: () =>
                                  context.read<TrackerProvider>().deleteTracker(t.id),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                todayVal != null
                                    ? 'Today: $todayVal${t.unit != null ? ' ${t.unit}' : ''}'
                                    : 'No entry logged today',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: todayVal != null
                                      ? colorScheme.primary
                                      : colorScheme.onSurface.withOpacity(0.55),
                                  fontWeight: todayVal != null
                                      ? FontWeight.w600
                                      : FontWeight.w400,
                                ),
                              ),
                            ),
                            ElevatedButton(
                              onPressed: () => _logTrackerEntry(context, t),
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 8),
                              ),
                              child: Text(todayVal != null ? 'Update' : 'Log'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openCreateEditor(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('New Tracker'),
      ),
    );
  }

  void _logTrackerEntry(BuildContext context, TrackerModel t) {
    final now = DateTime.now();
    if (t.type == TrackerType.yesNo) {
      _submitEntry(context, t, 'Completed');
      return;
    }

    if (t.type == TrackerType.mood) {
      const moods = ['😄 Great', '🙂 Good', '😐 Neutral', '😔 Low', '😤 Stressed'];
      showModalBottomSheet(
        context: context,
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
        builder: (ctx) => Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('How are you feeling?',
                  style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: moods
                    .map((m) => ChoiceChip(
                          label: Text(m),
                          selected: t.getEntry(now) == m,
                          onSelected: (_) {
                            Navigator.pop(ctx);
                            _submitEntry(context, t, m);
                          },
                        ))
                    .toList(),
              ),
              const SizedBox(height: 14),
            ],
          ),
        ),
      );
      return;
    }

    final ctrl = TextEditingController(text: t.getEntry(now) ?? '');
    final isJournal = t.type == TrackerType.journal;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text('${t.emoji} ${t.name}'),
        content: TextField(
          controller: ctrl,
          maxLines: isJournal ? 5 : 1,
          keyboardType:
              isJournal ? TextInputType.multiline : TextInputType.number,
          decoration: InputDecoration(
            labelText: isJournal
                ? 'Journal Entry'
                : 'Value${t.unit != null ? ' (${t.unit})' : ''}',
            hintText: isJournal ? 'Write your thoughts...' : 'Enter value',
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final val = ctrl.text.trim();
              if (val.isNotEmpty) {
                Navigator.pop(ctx);
                _submitEntry(context, t, val);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  Future<void> _submitEntry(
      BuildContext context, TrackerModel t, String value) async {
    final now = DateTime.now();
    final xp = await context.read<TrackerProvider>().logEntry(t.id, now, value);

    // Sync linked habits without double-rewarding XP
    final habitProv = context.read<HabitProvider>();
    for (final hid in t.linkedHabitIds) {
      final h = habitProv.getHabitById(hid);
      if (h != null && !h.isCompletedOnDate(now)) {
        await habitProv.markCompleteOnDate(hid, now, h.target);
      }
    }

    // Sync linked challenges without double-rewarding XP
    final challengeProv = context.read<ChallengeProvider>();
    for (final cid in t.linkedChallengeIds) {
      final c = challengeProv.getById(cid);
      if (c != null && !c.isCompletedOnDate(now)) {
        await challengeProv.toggleTodayComplete(cid, linkedHabitIds: t.linkedHabitIds);
      }
    }

    if (xp > 0 && context.mounted) {
      await context.read<UserProvider>().addXP(xp);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Logged ${t.name} (+$xp XP)')),
      );
    } else if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text('Updated ${t.name} (linked activity XP synced)')),
      );
    }
  }

  void _showHistorySheet(BuildContext context, TrackerModel t) {
    final entries = t.history.entries.toList()
      ..sort((a, b) => b.key.compareTo(a.key));
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => entries.isEmpty
          ? const Padding(
              padding: EdgeInsets.all(32),
              child: Text('No entries recorded yet.'),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: entries.length,
              separatorBuilder: (_, __) => const Divider(),
              itemBuilder: (_, i) => ListTile(
                title: Text(entries[i].key,
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text(
                    '${entries[i].value}${t.unit != null ? ' ${t.unit}' : ''}'),
              ),
            ),
    );
  }

  void _openCreateEditor(BuildContext context, {TrackerModel? existing}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => _TrackerEditorSheet(existing: existing),
    );
  }
}

class _TrackerEditorSheet extends StatefulWidget {
  final TrackerModel? existing;
  const _TrackerEditorSheet({this.existing});

  @override
  State<_TrackerEditorSheet> createState() => _TrackerEditorSheetState();
}

class _TrackerEditorSheetState extends State<_TrackerEditorSheet> {
  final _nameCtrl = TextEditingController();
  final _targetCtrl = TextEditingController();
  final _unitCtrl = TextEditingController();

  TrackerType _type = TrackerType.yesNo;
  String _emoji = '📊';
  String _colorHex = '2D6A4F';
  String _frequency = 'daily';
  List<String> _linkedHabits = [];
  List<String> _linkedChallenges = [];

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    if (e != null) {
      _nameCtrl.text = e.name;
      _targetCtrl.text = e.target?.toStringAsFixed(0) ?? '';
      _unitCtrl.text = e.unit ?? '';
      _type = e.type;
      _emoji = e.emoji;
      _colorHex = e.colorHex;
      _frequency = e.frequency;
      _linkedHabits = List.from(e.linkedHabitIds);
      _linkedChallenges = List.from(e.linkedChallengeIds);
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _targetCtrl.dispose();
    _unitCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final habits = context.watch<HabitProvider>().activeHabits;
    final challenges = context.watch<ChallengeProvider>().activeChallenges;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.existing == null ? 'New Custom Tracker' : 'Edit Tracker',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _nameCtrl,
              decoration: const InputDecoration(
                labelText: 'Tracker Name',
                hintText: 'e.g. Gratitude Journal, Deep Work, Mood',
              ),
            ),
            const SizedBox(height: 12),
            Text('Tracker Type', style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: TrackerType.values.map((t) {
                final label = const {
                  TrackerType.yesNo: 'Yes/No',
                  TrackerType.goal: 'Goal',
                  TrackerType.time: 'Time',
                  TrackerType.count: 'Count',
                  TrackerType.mood: 'Mood',
                  TrackerType.journal: 'Journal',
                }[t]!;
                return ChoiceChip(
                  label: Text(label),
                  selected: _type == t,
                  onSelected: (_) => setState(() => _type = t),
                );
              }).toList(),
            ),
            if (_type == TrackerType.goal ||
                _type == TrackerType.time ||
                _type == TrackerType.count) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _targetCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Target'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _unitCtrl,
                      decoration: const InputDecoration(
                          labelText: 'Unit (e.g. min, pages)'),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 12),
            Text('Icon', style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 6),
            SizedBox(
              height: 42,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: AppConstants.habitEmojis.take(20).map((e) {
                  return GestureDetector(
                    onTap: () => setState(() => _emoji = e),
                    child: Container(
                      width: 40,
                      margin: const EdgeInsets.only(right: 6),
                      decoration: BoxDecoration(
                        color: e == _emoji
                            ? Theme.of(context)
                                .colorScheme
                                .primary
                                .withOpacity(0.15)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Center(
                          child: Text(e, style: const TextStyle(fontSize: 22))),
                    ),
                  );
                }).toList(),
              ),
            ),
            if (habits.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text('Connect with Habits (no duplicate XP)',
                  style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                children: habits.map((h) {
                  final sel = _linkedHabits.contains(h.id);
                  return FilterChip(
                    label: Text('${h.emoji} ${h.name}'),
                    selected: sel,
                    onSelected: (v) => setState(() {
                      v ? _linkedHabits.add(h.id) : _linkedHabits.remove(h.id);
                    }),
                  );
                }).toList(),
              ),
            ],
            if (challenges.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text('Connect with Challenges',
                  style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                children: challenges.map((c) {
                  final sel = _linkedChallenges.contains(c.id);
                  return FilterChip(
                    label: Text('${c.emoji} ${c.name}'),
                    selected: sel,
                    onSelected: (v) => setState(() {
                      v
                          ? _linkedChallenges.add(c.id)
                          : _linkedChallenges.remove(c.id);
                    }),
                  );
                }).toList(),
              ),
            ],
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  if (_nameCtrl.text.trim().isEmpty) return;
                  final model = widget.existing ??
                      TrackerModel(
                        id: const Uuid().v4(),
                        name: _nameCtrl.text.trim(),
                        type: _type,
                        startDate: DateTime.now(),
                      );
                  model
                    ..name = _nameCtrl.text.trim()
                    ..type = _type
                    ..emoji = _emoji
                    ..colorHex = _colorHex
                    ..frequency = _frequency
                    ..target = double.tryParse(_targetCtrl.text.trim())
                    ..unit = _unitCtrl.text.trim().isEmpty
                        ? null
                        : _unitCtrl.text.trim()
                    ..linkedHabitIds = _linkedHabits
                    ..linkedChallengeIds = _linkedChallenges;

                  final prov = context.read<TrackerProvider>();
                  if (widget.existing != null) {
                    await prov.updateTracker(model);
                  } else {
                    await prov.addTracker(model);
                  }
                  if (context.mounted) Navigator.pop(context);
                },
                child: Text(
                    widget.existing != null ? 'Update Tracker' : 'Save Tracker'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
