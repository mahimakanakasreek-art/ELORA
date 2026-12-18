import 'package:hive/hive.dart';
import '../models/habit_model.dart';
import '../core/constants/app_constants.dart';

class HabitService {
  static Box<HabitModel>? _box;

  static Future<void> init() async {
    if (Hive.isBoxOpen(AppConstants.habitsBox)) {
      _box = Hive.box<HabitModel>(AppConstants.habitsBox);
    } else {
      _box = await Hive.openBox<HabitModel>(AppConstants.habitsBox);
    }
  }

  Box<HabitModel> get _habitsBox {
    if (_box != null && _box!.isOpen) return _box!;
    if (Hive.isBoxOpen(AppConstants.habitsBox)) {
      _box = Hive.box<HabitModel>(AppConstants.habitsBox);
      return _box!;
    }
    throw StateError('Habits box not open');
  }

  List<HabitModel> get allHabits => _habitsBox.values.toList();

  List<HabitModel> get activeHabits =>
      _habitsBox.values.where((h) => !h.isArchived && !h.isPaused).toList();

  HabitModel? getHabitById(String id) => _habitsBox.get(id);

  Future<void> addHabit(HabitModel habit) async {
    await _habitsBox.put(habit.id, habit);
  }

  Future<void> updateHabit(HabitModel habit) async {
    await _habitsBox.put(habit.id, habit);
  }

  Future<void> deleteHabit(String id) async {
    await _habitsBox.delete(id);
  }

  Future<void> archiveHabit(String id, {bool archive = true}) async {
    final habit = getHabitById(id);
    if (habit != null) {
      habit.isArchived = archive;
      await habit.save();
    }
  }

  Future<void> pauseHabit(String id, {bool pause = true}) async {
    final habit = getHabitById(id);
    if (habit != null) {
      habit.isPaused = pause;
      await habit.save();
    }
  }

  Future<void> markComplete(String id, DateTime date, double amount) async {
    final habit = getHabitById(id);
    if (habit == null) return;
    habit.markComplete(date, amount);
  }

  Future<void> unmarkComplete(String id, DateTime date) async {
    final habit = getHabitById(id);
    if (habit == null) return;
    habit.unmarkComplete(date);
  }

  List<HabitModel> getHabitsForDate(DateTime date) {
    return _habitsBox.values
        .where((h) => h.isScheduledForDay(date))
        .toList();
  }

  double getCompletionRate(DateTime date) {
    final habitsForDate = getHabitsForDate(date);
    if (habitsForDate.isEmpty) return 0.0;
    final completed =
        habitsForDate.where((h) => h.isCompletedOnDate(date)).length;
    return completed / habitsForDate.length;
  }

  Map<String, double> getWeeklyCompletionRates() {
    final rates = <String, double>{};
    final today = DateTime.now();
    for (int i = 6; i >= 0; i--) {
      final date = today.subtract(Duration(days: i));
      final key = '${date.month}/${date.day}';
      rates[key] = getCompletionRate(date);
    }
    return rates;
  }

  Map<DateTime, double> getMonthlyCompletionRates(int year, int month) {
    final rates = <DateTime, double>{};
    final start = DateTime(year, month, 1);
    final end = DateTime(year, month + 1, 0);
    DateTime d = start;
    while (!d.isAfter(end)) {
      rates[d] = getCompletionRate(d);
      d = d.add(const Duration(days: 1));
    }
    return rates;
  }

  Map<String, dynamic> exportHistory() {
    final export = <String, dynamic>{};
    for (final habit in allHabits) {
      export[habit.id] = habit.toJson();
    }
    return export;
  }
}
