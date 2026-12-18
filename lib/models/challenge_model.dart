import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:intl/intl.dart';

part 'challenge_model.g.dart';

@HiveType(typeId: 3)
class ChallengeModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  String description;

  @HiveField(3)
  String category;

  @HiveField(4)
  DateTime startDate;

  @HiveField(5)
  DateTime endDate;

  @HiveField(6)
  double dailyTarget;

  @HiveField(7)
  String frequency; // 'daily', 'weekdays', 'custom'

  @HiveField(8)
  String notes;

  @HiveField(9)
  Map<String, bool> completionHistory;

  @HiveField(10)
  bool isActive;

  @HiveField(11)
  bool isPaused;

  @HiveField(12)
  String emoji;

  @HiveField(13)
  String colorHex;

  @HiveField(14)
  DateTime createdAt;

  @HiveField(15)
  String unit;

  @HiveField(16)
  bool isMarkedCompleted;

  ChallengeModel({
    required this.id,
    required this.name,
    this.description = '',
    this.category = 'Self-improvement',
    required this.startDate,
    required this.endDate,
    this.dailyTarget = 1.0,
    this.frequency = 'daily',
    this.notes = '',
    Map<String, bool>? completionHistory,
    this.isActive = true,
    this.isPaused = false,
    this.emoji = '🎯',
    this.colorHex = '1B4332',
    DateTime? createdAt,
    this.unit = 'day',
    this.isMarkedCompleted = false,
  })  : completionHistory = completionHistory ?? {},
        createdAt = createdAt ?? DateTime.now();

  static final DateFormat _fmt = DateFormat('yyyy-MM-dd');

  static String dateKey(DateTime date) => _fmt.format(date);

  DateTime _dayOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  Color get color {
    final clean = colorHex.replaceAll('#', '').trim();
    final full = clean.length == 6 ? 'FF$clean' : clean;
    return Color(int.tryParse(full, radix: 16) ?? 0xFF1B4332);
  }

  bool get isCompleted {
    if (isMarkedCompleted) return true;
    final today = _dayOnly(DateTime.now());
    return today.isAfter(_dayOnly(endDate)) || progress >= 1.0;
  }

  bool get isUpcoming => _dayOnly(DateTime.now()).isBefore(_dayOnly(startDate));

  bool get isCurrentlyActive =>
      isActive && !isPaused && !isCompleted && !isUpcoming;

  double get progress {
    final total = totalDays;
    if (total == 0) return 0.0;
    return (completedDays / total).clamp(0.0, 1.0);
  }

  int get totalDays {
    int count = 0;
    DateTime d = _dayOnly(startDate);
    final end = _dayOnly(endDate);
    while (!d.isAfter(end)) {
      if (_isScheduled(d)) count++;
      d = d.add(const Duration(days: 1));
    }
    return count;
  }

  int get completedDays => completionHistory.values.where((v) => v).length;

  int get remainingDays {
    final today = _dayOnly(DateTime.now());
    final end = _dayOnly(endDate);
    if (today.isAfter(end)) return 0;
    int count = 0;
    DateTime d = today.isBefore(_dayOnly(startDate)) ? _dayOnly(startDate) : today;
    while (!d.isAfter(end)) {
      if (_isScheduled(d)) count++;
      d = d.add(const Duration(days: 1));
    }
    return count;
  }

  int get daysRemaining => remainingDays;

  bool isScheduledForDay(DateTime date) => _isScheduled(date);

  bool _isScheduled(DateTime date) {
    final d = _dayOnly(date);
    if (d.isBefore(_dayOnly(startDate)) || d.isAfter(_dayOnly(endDate))) {
      return false;
    }
    switch (frequency) {
      case 'weekdays':
        return d.weekday >= 1 && d.weekday <= 5;
      case 'daily':
      default:
        return true;
    }
  }

  bool isCompletedOnDate(DateTime date) =>
      completionHistory[dateKey(date)] == true;

  bool isCompletedOn(DateTime date) => isCompletedOnDate(date);

  void markComplete(DateTime date, {bool completed = true}) {
    if (completed) {
      completionHistory[dateKey(date)] = true;
    } else {
      completionHistory.remove(dateKey(date));
    }
    if (isInBox) save();
  }

  int get currentStreak {
    int streak = 0;
    DateTime date = _dayOnly(DateTime.now());
    final start = _dayOnly(startDate);
    if (!isCompletedOnDate(date)) {
      date = date.subtract(const Duration(days: 1));
    }
    while (!date.isBefore(start)) {
      if (!_isScheduled(date)) {
        date = date.subtract(const Duration(days: 1));
        continue;
      }
      if (!isCompletedOnDate(date)) break;
      streak++;
      date = date.subtract(const Duration(days: 1));
    }
    return streak;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'category': category,
        'startDate': startDate.toIso8601String(),
        'endDate': endDate.toIso8601String(),
        'dailyTarget': dailyTarget,
        'frequency': frequency,
        'notes': notes,
        'completionHistory': completionHistory,
        'isActive': isActive,
        'isPaused': isPaused,
        'emoji': emoji,
        'colorHex': colorHex,
        'createdAt': createdAt.toIso8601String(),
        'unit': unit,
        'isMarkedCompleted': isMarkedCompleted,
      };

  factory ChallengeModel.fromJson(Map<String, dynamic> json) => ChallengeModel(
        id: json['id'] as String,
        name: json['name'] as String,
        description: (json['description'] as String?) ?? '',
        category: (json['category'] as String?) ?? 'Self-improvement',
        startDate: DateTime.parse(json['startDate'] as String),
        endDate: DateTime.parse(json['endDate'] as String),
        dailyTarget: ((json['dailyTarget'] as num?) ?? 1.0).toDouble(),
        frequency: (json['frequency'] as String?) ?? 'daily',
        notes: (json['notes'] as String?) ?? '',
        completionHistory: ((json['completionHistory'] as Map?) ?? {})
            .map((k, v) => MapEntry(k.toString(), v as bool)),
        isActive: (json['isActive'] as bool?) ?? true,
        isPaused: (json['isPaused'] as bool?) ?? false,
        emoji: (json['emoji'] as String?) ?? '🎯',
        colorHex: (json['colorHex'] as String?) ?? '1B4332',
        createdAt: json['createdAt'] != null
            ? DateTime.parse(json['createdAt'] as String)
            : DateTime.now(),
        unit: (json['unit'] as String?) ?? 'day',
        isMarkedCompleted: (json['isMarkedCompleted'] as bool?) ?? false,
      );
}
