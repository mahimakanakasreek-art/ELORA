import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:intl/intl.dart';

part 'habit_model.g.dart';

@HiveType(typeId: 1)
enum HabitType {
  @HiveField(0)
  yesNo,

  @HiveField(1)
  numeric,

  @HiveField(2)
  timeBased,

  @HiveField(3)
  countBased,
}

@HiveType(typeId: 2)
enum HabitFrequency {
  @HiveField(0)
  daily,

  @HiveField(1)
  weekdays,

  @HiveField(2)
  custom,
}

@HiveType(typeId: 0)
class HabitModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  String emoji;

  @HiveField(3)
  String colorHex;

  @HiveField(4)
  HabitType type;

  @HiveField(5)
  double target;

  @HiveField(6)
  String unit;

  @HiveField(7)
  HabitFrequency frequency;

  @HiveField(8)
  List<int> selectedDays; // 1=Mon, 7=Sun

  @HiveField(9)
  DateTime startDate;

  @HiveField(10)
  DateTime? endDate;

  @HiveField(11)
  String? reminderTime; // "HH:mm"

  @HiveField(12)
  Map<String, double> completionHistory; // 'yyyy-MM-dd' -> amount

  @HiveField(13)
  DateTime createdAt;

  @HiveField(14)
  bool isArchived;

  @HiveField(15)
  bool isPaused;

  @HiveField(16)
  String? description;

  @HiveField(17)
  List<String> linkedChallengeIds;

  HabitModel({
    required this.id,
    required this.name,
    this.emoji = '🌱',
    this.colorHex = '1B4332',
    this.type = HabitType.yesNo,
    this.target = 1.0,
    this.unit = 'times',
    this.frequency = HabitFrequency.daily,
    List<int>? selectedDays,
    required this.startDate,
    this.endDate,
    this.reminderTime,
    Map<String, double>? completionHistory,
    DateTime? createdAt,
    this.isArchived = false,
    this.isPaused = false,
    this.description,
    List<String>? linkedChallengeIds,
  })  : selectedDays = selectedDays ?? [1, 2, 3, 4, 5, 6, 7],
        completionHistory = completionHistory ?? {},
        createdAt = createdAt ?? DateTime.now(),
        linkedChallengeIds = linkedChallengeIds ?? [];

  static final DateFormat _dateFormat = DateFormat('yyyy-MM-dd');

  static String dateKey(DateTime date) => _dateFormat.format(date);

  Color get color {
    final clean = colorHex.replaceAll('#', '').trim();
    final full = clean.length == 6 ? 'FF$clean' : clean;
    return Color(int.tryParse(full, radix: 16) ?? 0xFF1B4332);
  }

  DateTime _dayOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  bool isScheduledForDay(DateTime date) {
    if (isArchived || isPaused) return false;
    final d = _dayOnly(date);
    final start = _dayOnly(startDate);
    if (d.isBefore(start)) return false;
    if (endDate != null && d.isAfter(_dayOnly(endDate!))) return false;

    switch (frequency) {
      case HabitFrequency.daily:
        return true;
      case HabitFrequency.weekdays:
        return d.weekday >= 1 && d.weekday <= 5;
      case HabitFrequency.custom:
        return selectedDays.contains(d.weekday);
    }
  }

  bool isScheduledFor(DateTime date) => isScheduledForDay(date);

  double getCompletionForDate(DateTime date) =>
      completionHistory[dateKey(date)] ?? 0.0;

  double completionAmountOn(DateTime date) => getCompletionForDate(date);

  bool isCompletedOnDate(DateTime date) {
    final amount = getCompletionForDate(date);
    if (type == HabitType.yesNo) return amount >= 1.0;
    return amount >= target;
  }

  bool isCompletedOn(DateTime date) => isCompletedOnDate(date);

  bool get isCompletedToday => isCompletedOnDate(DateTime.now());

  void markComplete(DateTime date, [double? amount]) {
    completionHistory[dateKey(date)] = amount ?? target;
    if (isInBox) save();
  }

  void unmarkComplete(DateTime date) {
    completionHistory.remove(dateKey(date));
    if (isInBox) save();
  }

  int get currentStreak {
    int streak = 0;
    DateTime date = _dayOnly(DateTime.now());
    final start = _dayOnly(startDate);

    if (!isCompletedOnDate(date)) {
      date = date.subtract(const Duration(days: 1));
    }

    int guard = 0;
    while (!date.isBefore(start) && guard < 3650) {
      guard++;
      if (!isScheduledForDay(date)) {
        date = date.subtract(const Duration(days: 1));
        continue;
      }
      if (!isCompletedOnDate(date)) break;
      streak++;
      date = date.subtract(const Duration(days: 1));
    }
    return streak;
  }

  int get longestStreak {
    int maxStreak = 0;
    int currentRun = 0;
    DateTime date = _dayOnly(startDate);
    final today = _dayOnly(DateTime.now());

    while (!date.isAfter(today)) {
      if (isScheduledForDay(date)) {
        if (isCompletedOnDate(date)) {
          currentRun++;
          if (currentRun > maxStreak) maxStreak = currentRun;
        } else {
          currentRun = 0;
        }
      }
      date = date.add(const Duration(days: 1));
    }
    return maxStreak;
  }

  double get overallCompletionRate {
    final scheduledDates = <DateTime>[];
    DateTime date = _dayOnly(startDate);
    final today = _dayOnly(DateTime.now());

    while (!date.isAfter(today)) {
      if (isScheduledForDay(date)) scheduledDates.add(date);
      date = date.add(const Duration(days: 1));
    }

    if (scheduledDates.isEmpty) return 0.0;
    final completed = scheduledDates.where(isCompletedOnDate).length;
    return completed / scheduledDates.length;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'emoji': emoji,
        'colorHex': colorHex,
        'type': type.index,
        'target': target,
        'unit': unit,
        'frequency': frequency.index,
        'selectedDays': selectedDays,
        'startDate': startDate.toIso8601String(),
        'endDate': endDate?.toIso8601String(),
        'reminderTime': reminderTime,
        'completionHistory': completionHistory,
        'createdAt': createdAt.toIso8601String(),
        'isArchived': isArchived,
        'isPaused': isPaused,
        'description': description,
        'linkedChallengeIds': linkedChallengeIds,
      };

  factory HabitModel.fromJson(Map<String, dynamic> json) => HabitModel(
        id: json['id'] as String,
        name: json['name'] as String,
        emoji: (json['emoji'] as String?) ?? '🌱',
        colorHex: (json['colorHex'] as String?) ?? '1B4332',
        type: HabitType.values[(json['type'] as int?) ?? 0],
        target: ((json['target'] as num?) ?? 1.0).toDouble(),
        unit: (json['unit'] as String?) ?? 'times',
        frequency: HabitFrequency.values[(json['frequency'] as int?) ?? 0],
        selectedDays: ((json['selectedDays'] as List?) ?? [1, 2, 3, 4, 5, 6, 7])
            .cast<int>(),
        startDate: DateTime.parse(json['startDate'] as String),
        endDate: json['endDate'] != null
            ? DateTime.parse(json['endDate'] as String)
            : null,
        reminderTime: json['reminderTime'] as String?,
        completionHistory: ((json['completionHistory'] as Map?) ?? {})
            .map((k, v) => MapEntry(k.toString(), (v as num).toDouble())),
        createdAt: json['createdAt'] != null
            ? DateTime.parse(json['createdAt'] as String)
            : DateTime.now(),
        isArchived: (json['isArchived'] as bool?) ?? false,
        isPaused: (json['isPaused'] as bool?) ?? false,
        description: json['description'] as String?,
        linkedChallengeIds:
            ((json['linkedChallengeIds'] as List?) ?? []).cast<String>(),
      );

  factory HabitModel.empty() => HabitModel(
        id: '',
        name: '',
        emoji: '🌱',
        colorHex: '1B4332',
        type: HabitType.yesNo,
        target: 1.0,
        unit: 'times',
        frequency: HabitFrequency.daily,
        selectedDays: [1, 2, 3, 4, 5, 6, 7],
        startDate: DateTime.now(),
      );
}
