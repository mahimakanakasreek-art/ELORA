import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../providers/habit_provider.dart';
import '../../providers/user_provider.dart';
import '../../providers/garden_provider.dart';
import '../../models/habit_model.dart';
import '../../widgets/habit_card.dart';

class HabitsScreen extends StatefulWidget {
  const HabitsScreen({super.key});
  @override
  State<HabitsScreen> createState() => _HabitsScreenState();
}

class _HabitsScreenState extends State<HabitsScreen> {
  String _filter = 'All';
  final _filters = ['All', 'Daily', 'Active', 'Paused', 'Archived'];

  @override
  Widget build(BuildContext context) {
    final habitProvider = context.watch<HabitProvider>();
    final colorScheme = Theme.of(context).colorScheme;

    List<HabitModel> habits;
    switch (_filter) {
      case 'Daily':
        habits = habitProvider.activeHabits
            .where((h) => h.frequency == HabitFrequency.daily)
            .toList();
        break;
      case 'Active':
        habits = habitProvider.activeHabits;
        break;
      case 'Paused':
        habits = habitProvider.pausedHabits;
        break;
      case 'Archived':
        habits = habitProvider.archivedHabits;
        break;
      default:
        habits = habitProvider.allHabits;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Habits'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_rounded),
            onPressed: () => context.push('/habits/add'),
            tooltip: 'Add habit',
          ),
        ],
      ),
      body: Column(
        children: [
          SizedBox(
            height: 52,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              children: _filters.map((f) {
                final selected = _filter == f;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(f),
                    selected: selected,
                    onSelected: (_) => setState(() => _filter = f),
                    selectedColor: colorScheme.primary.withOpacity(0.15),
                    checkmarkColor: colorScheme.primary,
                    labelStyle: GoogleFonts.lato(
                      fontSize: 13,
                      color:
                          selected ? colorScheme.primary : colorScheme.onSurface,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: habits.isEmpty
                ? _EmptyState(
                    filter: _filter,
                    onAdd: () => context.push('/habits/add'),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
                    itemCount: habits.length,
                    itemBuilder: (ctx, i) {
                      final habit = habits[i];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Dismissible(
                          key: Key(habit.id),
                          direction: DismissDirection.endToStart,
                          background: Container(
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: 20),
                            decoration: BoxDecoration(
                              color: Colors.red.shade50,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(Icons.delete_outline_rounded,
                                color: Colors.red.shade400),
                          ),
                          confirmDismiss: (_) =>
                              _confirmDelete(context, habit.name),
                          onDismissed: (_) => context
                              .read<HabitProvider>()
                              .deleteHabit(habit.id),
                          child: HabitCard(
                            habit: habit,
                            onTap: () => _showHabitOptions(habit),
                            onToggle: () => _completeHabit(habit),
                            onLogAmount: (val) =>
                                _completeHabit(habit, amount: val),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/habits/add'),
        tooltip: 'Add Habit',
        child: const Icon(Icons.add_rounded),
      ),
    );
  }

  Future<void> _completeHabit(HabitModel habit, {double? amount}) async {
    final habitProv = context.read<HabitProvider>();
    final xp = amount != null
        ? await habitProv.markCompleteOnDate(habit.id, DateTime.now(), amount)
        : await habitProv.toggleCompletion(habit.id);
    if (xp > 0 && mounted) {
      await context.read<UserProvider>().addXP(xp);
      await context.read<UserProvider>().incrementHabitsCompleted();
      await context.read<GardenProvider>().onHabitsCompleted(1);
    }
  }

  void _showHabitOptions(HabitModel habit) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: Text(habit.emoji, style: const TextStyle(fontSize: 26)),
                title: Text(habit.name,
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text(
                  'Streak: ${habit.currentStreak} days • Longest: ${habit.longestStreak} days • Rate: ${(habit.overallCompletionRate * 100).round()}%',
                ),
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.edit_outlined),
                title: const Text('Edit Habit'),
                onTap: () {
                  Navigator.pop(ctx);
                  context.push('/habits/edit/${habit.id}');
                },
              ),
              ListTile(
                leading: Icon(habit.isPaused
                    ? Icons.play_arrow_rounded
                    : Icons.pause_rounded),
                title: Text(habit.isPaused ? 'Resume Habit' : 'Pause Habit'),
                onTap: () {
                  Navigator.pop(ctx);
                  context
                      .read<HabitProvider>()
                      .pauseHabit(habit.id, pause: !habit.isPaused);
                },
              ),
              ListTile(
                leading: Icon(habit.isArchived
                    ? Icons.unarchive_outlined
                    : Icons.archive_outlined),
                title: Text(
                    habit.isArchived ? 'Unarchive Habit' : 'Archive Habit'),
                onTap: () {
                  Navigator.pop(ctx);
                  context
                      .read<HabitProvider>()
                      .archiveHabit(habit.id, archive: !habit.isArchived);
                },
              ),
              ListTile(
                leading:
                    const Icon(Icons.delete_outline_rounded, color: Colors.red),
                title: const Text('Delete Habit',
                    style: TextStyle(color: Colors.red)),
                onTap: () async {
                  Navigator.pop(ctx);
                  final ok = await _confirmDelete(context, habit.name);
                  if (ok == true && mounted) {
                    await context.read<HabitProvider>().deleteHabit(habit.id);
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<bool?> _confirmDelete(BuildContext context, String name) {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Delete Habit?'),
        content: Text('Delete "$name"? This cannot be undone.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final String filter;
  final VoidCallback onAdd;
  const _EmptyState({required this.filter, required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('🌱', style: TextStyle(fontSize: 56)),
            const SizedBox(height: 16),
            Text(
              filter == 'All' ? 'No habits yet' : 'No $filter habits',
              style: Theme.of(context).textTheme.headlineMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            Text(
              filter == 'All'
                  ? 'Create your first habit and start building a better you.'
                  : 'No habits in this category yet.',
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
            if (filter == 'All') ...[
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: onAdd,
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Create Habit'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
