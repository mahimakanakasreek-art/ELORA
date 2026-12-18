import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../providers/habit_provider.dart';
import '../../providers/challenge_provider.dart';
import '../../providers/tracker_provider.dart';
import '../../core/theme/theme_provider.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime _selectedDay = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final habitProv = context.watch<HabitProvider>();
    final challengeProv = context.watch<ChallengeProvider>();
    final trackerProv = context.watch<TrackerProvider>();
    final themeProv = context.watch<ThemeProvider>();
    final colorScheme = Theme.of(context).colorScheme;

    final monthlyRate = _calculateMonthCompletion(habitProv, _focusedDay);
    final selectedHabits = habitProv.getHabitsForDate(_selectedDay);
    final selectedChallenges = challengeProv.challenges
        .where((c) => c.isScheduledForDay(_selectedDay))
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Calendar'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: colorScheme.primary.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  '${(monthlyRate * 100).round()}% Month',
                  style: GoogleFonts.lato(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: colorScheme.primary,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Legend
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _LegendItem(color: colorScheme.primary, label: 'Completed'),
                const _LegendItem(
                    color: Color(0xFFD4A853), label: 'Partial'),
                const _LegendItem(color: Color(0xFFC4867B), label: 'Missed'),
                _LegendItem(
                    color: colorScheme.outline.withOpacity(0.4),
                    label: 'Unscheduled'),
              ],
            ),
            const SizedBox(height: 10),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: TableCalendar(
                  firstDay: DateTime(2022, 1, 1),
                  lastDay: DateTime(2035, 12, 31),
                  focusedDay: _focusedDay,
                  selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                  calendarFormat: themeProv.calendarStyle == 'Compact'
                      ? CalendarFormat.twoWeeks
                      : CalendarFormat.month,
                  headerStyle: HeaderStyle(
                    formatButtonVisible: false,
                    titleCentered: true,
                    titleTextStyle: GoogleFonts.raleway(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  onDaySelected: (selected, focused) {
                    setState(() {
                      _selectedDay = selected;
                      _focusedDay = focused;
                    });
                  },
                  onPageChanged: (focused) {
                    setState(() => _focusedDay = focused);
                  },
                  calendarBuilders: CalendarBuilders(
                    defaultBuilder: (ctx, day, focused) =>
                        _buildDayCell(ctx, day, habitProv, themeProv, false),
                    todayBuilder: (ctx, day, focused) =>
                        _buildDayCell(ctx, day, habitProv, themeProv, false,
                            isToday: true),
                    selectedBuilder: (ctx, day, focused) =>
                        _buildDayCell(ctx, day, habitProv, themeProv, true),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              DateFormat('EEEE, MMMM d, yyyy').format(_selectedDay),
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 10),
            if (selectedHabits.isEmpty && selectedChallenges.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      const Text('🌿', style: TextStyle(fontSize: 28)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'No habits or challenges scheduled on this date.',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else ...[
              ...selectedHabits.map((h) {
                final done = h.isCompletedOnDate(_selectedDay);
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading:
                        Text(h.emoji, style: const TextStyle(fontSize: 22)),
                    title: Text(h.name),
                    subtitle: Text(done ? 'Completed' : 'Missed / Pending'),
                    trailing: Icon(
                      done ? Icons.check_circle : Icons.radio_button_unchecked,
                      color: done ? colorScheme.primary : colorScheme.outline,
                    ),
                  ),
                );
              }),
              ...selectedChallenges.map((c) {
                final done = c.isCompletedOnDate(_selectedDay);
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading:
                        Text(c.emoji, style: const TextStyle(fontSize: 22)),
                    title: Text('${c.name} (Challenge)'),
                    subtitle: Text(done ? 'Challenge day completed' : 'Pending'),
                    trailing: Icon(
                      done ? Icons.emoji_events : Icons.outlined_flag,
                      color: done ? colorScheme.primary : colorScheme.outline,
                    ),
                  ),
                );
              }),
            ],
            if (trackerProv.trackers.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text('Tracker Logs',
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 6),
              ...trackerProv.trackers.map((t) {
                final entry = t.getEntry(_selectedDay);
                if (entry == null) return const SizedBox.shrink();
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading:
                        Text(t.emoji, style: const TextStyle(fontSize: 20)),
                    title: Text(t.name),
                    subtitle: Text(entry),
                  ),
                );
              }),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDayCell(
    BuildContext context,
    DateTime day,
    HabitProvider habitProv,
    ThemeProvider themeProv,
    bool isSelected, {
    bool isToday = false,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final scheduled = habitProv.getHabitsForDate(day);
    final now = DateTime.now();
    final isFuture =
        DateTime(day.year, day.month, day.day).isAfter(DateTime(now.year, now.month, now.day));

    Color? fillColor;
    if (scheduled.isNotEmpty) {
      final completed = scheduled.where((h) => h.isCompletedOnDate(day)).length;
      if (completed == scheduled.length) {
        fillColor = colorScheme.primary;
      } else if (completed > 0) {
        fillColor = const Color(0xFFD4A853);
      } else if (!isFuture) {
        fillColor = const Color(0xFFC4867B);
      }
    }

    if (themeProv.calendarStyle == 'Minimal Dots') {
      return Container(
        margin: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: isSelected
              ? Border.all(color: colorScheme.primary, width: 2)
              : isToday
                  ? Border.all(color: colorScheme.secondary, width: 1.5)
                  : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('${day.day}', style: const TextStyle(fontSize: 12)),
            if (fillColor != null)
              Container(
                margin: const EdgeInsets.only(top: 2),
                width: 6,
                height: 6,
                decoration:
                    BoxDecoration(shape: BoxShape.circle, color: fillColor),
              ),
          ],
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isSelected
            ? colorScheme.primary
            : fillColor?.withOpacity(0.22) ?? Colors.transparent,
        border: isToday && !isSelected
            ? Border.all(color: colorScheme.primary, width: 1.5)
            : null,
      ),
      child: Center(
        child: Text(
          '${day.day}',
          style: TextStyle(
            fontSize: 13,
            fontWeight:
                isSelected || isToday ? FontWeight.w700 : FontWeight.w500,
            color: isSelected
                ? colorScheme.onPrimary
                : fillColor ?? colorScheme.onSurface,
          ),
        ),
      ),
    );
  }

  double _calculateMonthCompletion(HabitProvider habitProv, DateTime month) {
    final start = DateTime(month.year, month.month, 1);
    final end = DateTime(month.year, month.month + 1, 0);
    final today = DateTime.now();
    int scheduledDays = 0;
    int completedDays = 0;
    DateTime d = start;
    while (!d.isAfter(end) && !d.isAfter(today)) {
      final scheduled = habitProv.getHabitsForDate(d);
      if (scheduled.isNotEmpty) {
        scheduledDays++;
        if (scheduled.every((h) => h.isCompletedOnDate(d))) {
          completedDays++;
        }
      }
      d = d.add(const Duration(days: 1));
    }
    if (scheduledDays == 0) return 0.0;
    return completedDays / scheduledDays;
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;
  const _LegendItem({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(shape: BoxShape.circle, color: color),
        ),
        const SizedBox(width: 4),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
