import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';
import '../models/tracker_model.dart';
import '../services/xp_ledger_service.dart';
import '../services/notification_service.dart';
import '../core/constants/app_constants.dart';

class TrackerProvider extends ChangeNotifier {
  Box<TrackerModel>? _box;
  final XpLedgerService _ledger;
  List<TrackerModel> _trackers = [];

  TrackerProvider([XpLedgerService? ledger])
      : _ledger = ledger ?? XpLedgerService() {
    _loadIfOpen();
  }

  void _loadIfOpen() {
    if (Hive.isBoxOpen(AppConstants.trackersBox)) {
      _box = Hive.box<TrackerModel>(AppConstants.trackersBox);
      _trackers = _box!.values.toList();
    }
  }

  Future<void> init() async {
    if (!Hive.isBoxOpen(AppConstants.trackersBox)) {
      _box = await Hive.openBox<TrackerModel>(AppConstants.trackersBox);
    } else {
      _box = Hive.box<TrackerModel>(AppConstants.trackersBox);
    }
    _trackers = _box!.values.toList();
    notifyListeners();
  }

  List<TrackerModel> get trackers => List.unmodifiable(_trackers);
  List<TrackerModel> get activeTrackers =>
      _trackers.where((t) => t.isActive).toList();

  TrackerModel? getById(String id) {
    try {
      return _trackers.firstWhere((t) => t.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<TrackerModel> addTracker(TrackerModel tracker) async {
    if (tracker.id.isEmpty) {
      tracker.id = const Uuid().v4();
    }
    await _box?.put(tracker.id, tracker);
    await _syncReminder(tracker);
    _trackers = _box?.values.toList() ?? [];
    notifyListeners();
    return tracker;
  }

  Future<void> updateTracker(TrackerModel tracker) async {
    await _box?.put(tracker.id, tracker);
    await _syncReminder(tracker);
    _trackers = _box?.values.toList() ?? [];
    notifyListeners();
  }

  Future<void> deleteTracker(String id) async {
    await NotificationService.cancelReminder(id.hashCode);
    await _box?.delete(id);
    _trackers = _box?.values.toList() ?? [];
    notifyListeners();
  }

  /// Logs an entry for [date] and returns non-duplicate XP earned.
  Future<int> logEntry(String id, DateTime date, String value) async {
    final t = getById(id);
    if (t == null) return 0;
    t.recordEntry(date, value);
    _trackers = _box?.values.toList() ?? [];
    notifyListeners();

    return _ledger.claimTrackerXP(
      trackerId: t.id,
      date: date,
      linkedHabitIds: t.linkedHabitIds,
      linkedChallengeIds: t.linkedChallengeIds,
    );
  }

  Future<void> _syncReminder(TrackerModel t) async {
    if (t.reminderTime == null || !t.isActive) {
      await NotificationService.cancelReminder(t.id.hashCode);
      return;
    }
    final parts = t.reminderTime!.split(':');
    if (parts.length == 2) {
      await NotificationService.scheduleDailyReminder(
        id: t.id.hashCode,
        title: '${t.emoji} ${t.name}',
        body: 'Log your custom tracker in ELORA',
        hour: int.tryParse(parts[0]) ?? 9,
        minute: int.tryParse(parts[1]) ?? 0,
      );
    }
  }

  Future<void> replaceAllFromCloud(List<TrackerModel> items) async {
    for (final t in items) {
      await _box?.put(t.id, t);
    }
    _trackers = _box?.values.toList() ?? [];
    notifyListeners();
  }
}
