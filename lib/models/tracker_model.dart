import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:intl/intl.dart';

part 'tracker_model.g.dart';

@HiveType(typeId: 5)
enum TrackerType {
  @HiveField(0)
  yesNo,
  @HiveField(1)
  goal,
  @HiveField(2)
  time,
  @HiveField(3)
  count,
  @HiveField(4)
  mood,
  @HiveField(5)
  journal,
}

@HiveType(typeId: 6)
class TrackerModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  TrackerType type;

  @HiveField(3)
  String emoji;

  @HiveField(4)
  String colorHex;

  @HiveField(5)
  double? target;

  @HiveField(6)
  String? unit;

  @HiveField(7)
  String frequency; // 'daily', 'weekdays', 'weekly'

  @HiveField(8)
  String? reminderTime;

  @HiveField(9)
  DateTime startDate;

  @HiveField(10)
  DateTime? endDate;

  /// Key: 'yyyy-MM-dd', Value: string representation (number, mood label, journal text, or 'true')
  @HiveField(11)
  Map<String, String> history;

  @HiveField(12)
  List<String> linkedHabitIds;

  @HiveField(13)
  List<String> linkedChallengeIds;

  @HiveField(14)
  DateTime createdAt;

  @HiveField(15)
  bool isActive;

  TrackerModel({
    required this.id,
    required this.name,
    required this.type,
    this.emoji = '📊',
    this.colorHex = '2D6A4F',
    this.target,
    this.unit,
    this.frequency = 'daily',
    this.reminderTime,
    required this.startDate,
    this.endDate,
    Map<String, String>? history,
    List<String>? linkedHabitIds,
    List<String>? linkedChallengeIds,
    DateTime? createdAt,
    this.isActive = true,
  })  : history = history ?? {},
        linkedHabitIds = linkedHabitIds ?? [],
        linkedChallengeIds = linkedChallengeIds ?? [],
        createdAt = createdAt ?? DateTime.now();

  static final DateFormat _fmt = DateFormat('yyyy-MM-dd');
  static String dateKey(DateTime d) => _fmt.format(d);

  Color get color {
    final clean = colorHex.replaceAll('#', '').trim();
    final full = clean.length == 6 ? 'FF$clean' : clean;
    return Color(int.tryParse(full, radix: 16) ?? 0xFF2D6A4F);
  }

  String get typeLabel {
    switch (type) {
      case TrackerType.yesNo:
        return 'Yes / No';
      case TrackerType.goal:
        return 'Goal Tracker';
      case TrackerType.time:
        return 'Time Tracker';
      case TrackerType.count:
        return 'Count Tracker';
      case TrackerType.mood:
        return 'Mood Tracker';
      case TrackerType.journal:
        return 'Journal Tracker';
    }
  }

  void recordEntry(DateTime date, String value) {
    history[dateKey(date)] = value;
    if (isInBox) save();
  }

  void removeEntry(DateTime date) {
    history.remove(dateKey(date));
    if (isInBox) save();
  }

  String? getEntry(DateTime date) => history[dateKey(date)];

  bool hasEntryToday() => history.containsKey(dateKey(DateTime.now()));

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'type': type.index,
        'emoji': emoji,
        'colorHex': colorHex,
        'target': target,
        'unit': unit,
        'frequency': frequency,
        'reminderTime': reminderTime,
        'startDate': startDate.toIso8601String(),
        'endDate': endDate?.toIso8601String(),
        'history': history,
        'linkedHabitIds': linkedHabitIds,
        'linkedChallengeIds': linkedChallengeIds,
        'createdAt': createdAt.toIso8601String(),
        'isActive': isActive,
      };

  factory TrackerModel.fromJson(Map<String, dynamic> json) => TrackerModel(
        id: json['id'] as String,
        name: json['name'] as String,
        type: TrackerType.values[(json['type'] as int?) ?? 0],
        emoji: (json['emoji'] as String?) ?? '📊',
        colorHex: (json['colorHex'] as String?) ?? '2D6A4F',
        target: (json['target'] as num?)?.toDouble(),
        unit: json['unit'] as String?,
        frequency: (json['frequency'] as String?) ?? 'daily',
        reminderTime: json['reminderTime'] as String?,
        startDate: DateTime.parse(json['startDate'] as String),
        endDate: json['endDate'] != null
            ? DateTime.parse(json['endDate'] as String)
            : null,
        history: ((json['history'] as Map?) ?? {})
            .map((k, v) => MapEntry(k.toString(), v.toString())),
        linkedHabitIds:
            ((json['linkedHabitIds'] as List?) ?? []).cast<String>(),
        linkedChallengeIds:
            ((json['linkedChallengeIds'] as List?) ?? []).cast<String>(),
        createdAt: json['createdAt'] != null
            ? DateTime.parse(json['createdAt'] as String)
            : DateTime.now(),
        isActive: (json['isActive'] as bool?) ?? true,
      );
}
