import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/habit_model.dart';
import '../services/habit_service.dart';
import '../services/xp_ledger_service.dart';
import '../services/notification_service.dart';
import '../core/constants/app_constants.dart';

class HabitProvider extends ChangeNotifier {
  final HabitService _service;
  final XpLedgerService _ledger;
  List<HabitModel> _habits = [];

  HabitProvider(this._service, [XpLedgerService? ledger])
      : _ledger = ledger ?? XpLedgerService() {
    _loadHabits();
  }

  List<HabitModel> get habits => List.unmodifiable(_habits);
  List<HabitModel> get allHabits => List.unmodifiable(_habits);

  List<HabitModel> get activeHabits =>
      _habits.where((h) => !h.isArchived && !h.isPaused).toList();

  List<HabitModel> get pausedHabits =>
      _habits.where((h) => h.isPaused && !h.isArchived).toList();

  List<HabitModel> get archivedHabits =>
      _habits.where((h) => h.isArchived).toList();

  List<HabitModel> get todaysHabits {
    final today = DateTime.now();
    return activeHabits.where((h) => h.isScheduledForDay(today)).toList();
  }

  List<HabitModel> get completedTodayHabits {
    final today = DateTime.now();
    return todaysHabits.where((h) => h.isCompletedOnDate(today)).toList();
  }

  double get todayCompletionRate {
    final today = todaysHabits;
    if (today.isEmpty) return 0.0;
    return completedTodayHabits.length / today.length;
  }

  double completionRateForDate(DateTime date) {
    final scheduled = getHabitsForDate(date);
    if (scheduled.isEmpty) return 0.0;
    final completed =
        scheduled.where((h) => h.isCompletedOnDate(date)).length;
    return completed / scheduled.length;
  }

  int get currentBestStreak {
    if (_habits.isEmpty) return 0;
    return _habits
        .map((h) => h.currentStreak)
        .reduce((a, b) => a > b ? a : b);
  }

  int get longestEverStreak {
    if (_habits.isEmpty) return 0;
    return _habits
        .map((h) => h.longestStreak)
        .reduce((a, b) => a > b ? a : b);
  }

  List<HabitModel> getHabitsForDate(DateTime date) =>
      _habits.where((h) => h.isScheduledForDay(date)).toList();

  HabitModel? getHabitById(String id) {
    try {
      return _habits.firstWhere((h) => h.id == id);
    } catch (_) {
      return null;
    }
  }

  void _loadHabits() {
    _habits = _service.allHabits;
    notifyListeners();
  }

  Future<HabitModel> addHabit(HabitModel habit) async {
    if (habit.id.isEmpty) {
      habit.id = const Uuid().v4();
    }
    await _service.addHabit(habit);
    await _syncReminder(habit);
    _habits = _service.allHabits;
    notifyListeners();
    return habit;
  }

  Future<void> updateHabit(HabitModel habit) async {
    await _service.updateHabit(habit);
    await _syncReminder(habit);
    _habits = _service.allHabits;
    notifyListeners();
  }

  Future<void> deleteHabit(String id) async {
    await NotificationService.cancelReminder(id.hashCode);
    await _service.deleteHabit(id);
    _habits = _service.allHabits;
    notifyListeners();
  }

  Future<void> archiveHabit(String id, {bool archive = true}) async {
    await _service.archiveHabit(id, archive: archive);
    _habits = _service.allHabits;
    notifyListeners();
  }

  Future<void> pauseHabit(String id, {bool pause = true}) async {
    await _service.pauseHabit(id, pause: pause);
    _habits = _service.allHabits;
    notifyListeners();
  }

  /// Toggles or increments completion for today and returns XP earned (0 if uncompleted or already rewarded).
  Future<int> toggleCompletion(String id, {double? amount}) async {
    final habit = getHabitById(id);
    if (habit == null) return 0;
    final today = DateTime.now();

    if (habit.isCompletedOnDate(today) && amount == null) {
      await _service.unmarkComplete(id, today);
      _habits = _service.allHabits;
      notifyListeners();
      return 0;
    } else {
      final completionAmount = amount ?? habit.target;
      await _service.markComplete(id, today, completionAmount);
      _habits = _service.allHabits;
      notifyListeners();

      if (habit.isCompletedOnDate(today)) {
        final xp = await _ledger.claimHabitXP(
          habitId: habit.id,
          date: today,
          linkedChallengeIds: habit.linkedChallengeIds,
        );
        return xp;
      }
      return 0;
    }
  }

  Future<int> markCompleteOnDate(
      String id, DateTime date, double amount) async {
    final habit = getHabitById(id);
    if (habit == null) return 0;
    await _service.markComplete(id, date, amount);
    _habits = _service.allHabits;
    notifyListeners();
    if (habit.isCompletedOnDate(date)) {
      return _ledger.claimHabitXP(
        habitId: habit.id,
        date: date,
        linkedChallengeIds: habit.linkedChallengeIds,
      );
    }
    return 0;
  }

  Map<String, int> weeklyProgress() {
    final now = DateTime.now();
    final result = <String, int>{};
    const labels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    for (int i = 6; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      final scheduled = getHabitsForDate(date);
      final completed =
          scheduled.where((h) => h.isCompletedOnDate(date)).length;
      final label = labels[date.weekday - 1];
      result[label] = scheduled.isEmpty
          ? 0
          : ((completed / scheduled.length) * 100).round();
    }
    return result;
  }

  Future<void> _syncReminder(HabitModel habit) async {
    if (habit.reminderTime == null || habit.isArchived || habit.isPaused) {
      await NotificationService.cancelReminder(habit.id.hashCode);
      return;
    }
    final parts = habit.reminderTime!.split(':');
    if (parts.length == 2) {
      final h = int.tryParse(parts[0]) ?? 9;
      final m = int.tryParse(parts[1]) ?? 0;
      await NotificationService.scheduleDailyReminder(
        id: habit.id.hashCode,
        title: '${habit.emoji} ${habit.name}',
        body: 'Time for your daily habit in ELORA!',
        hour: h,
        minute: m,
      );
    }
  }

  Future<void> replaceAllFromCloud(List<HabitModel> cloudHabits) async {
    for (final h in cloudHabits) {
      await _service.updateHabit(h);
    }
    _loadHabits();
  }

  Future<void> refresh() async => _loadHabits();
}
