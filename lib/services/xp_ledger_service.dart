import 'package:hive/hive.dart';
import 'package:intl/intl.dart';
import '../core/constants/app_constants.dart';

/// Prevents duplicate XP awards for the same activity on the same day,
/// including when a Habit, Custom Tracker, and Challenge are linked together.
class XpLedgerService {
  static Box? _box;
  static final DateFormat _fmt = DateFormat('yyyy-MM-dd');

  static Future<void> init() async {
    if (Hive.isBoxOpen(AppConstants.xpLedgerBox)) {
      _box = Hive.box(AppConstants.xpLedgerBox);
    } else {
      _box = await Hive.openBox(AppConstants.xpLedgerBox);
    }
  }

  Box get _ledgerBox {
    if (_box != null && _box!.isOpen) return _box!;
    if (Hive.isBoxOpen(AppConstants.xpLedgerBox)) {
      _box = Hive.box(AppConstants.xpLedgerBox);
      return _box!;
    }
    throw StateError('XP Ledger box not open');
  }

  static String dateKey(DateTime d) => _fmt.format(d);

  bool hasAwarded(String activityKey) => _ledgerBox.containsKey(activityKey);

  /// Records the activity key and returns [xpAmount] if not yet awarded, else 0.
  Future<int> claimXP(String activityKey, int xpAmount) async {
    if (xpAmount <= 0) return 0;
    if (hasAwarded(activityKey)) return 0;
    await _ledgerBox.put(activityKey, {
      'xp': xpAmount,
      'awardedAt': DateTime.now().toIso8601String(),
    });
    return xpAmount;
  }

  /// Claims XP for a habit, ensuring linked challenges or trackers share a canonical key
  /// if [linkedChallengeIds] or [linkedTrackerIds] exist so the same real-world action
  /// cannot double-dip XP on the same date.
  Future<int> claimHabitXP({
    required String habitId,
    required DateTime date,
    List<String> linkedChallengeIds = const [],
  }) async {
    final dk = dateKey(date);
    final habitKey = 'habit:$habitId:$dk';
    if (hasAwarded(habitKey)) return 0;
    for (final cid in linkedChallengeIds) {
      if (hasAwarded('challenge:$cid:$dk')) {
        // Already rewarded via linked challenge today — mark habit key as satisfied without extra XP.
        await _ledgerBox.put(habitKey, {'xp': 0, 'linkedTo': cid});
        return 0;
      }
    }
    return claimXP(habitKey, AppConstants.xpDailyHabit);
  }

  Future<int> claimChallengeDayXP({
    required String challengeId,
    required DateTime date,
    List<String> linkedHabitIds = const [],
  }) async {
    final dk = dateKey(date);
    final cKey = 'challenge:$challengeId:$dk';
    if (hasAwarded(cKey)) return 0;

    // If a linked habit already claimed 10 XP today, top up only the difference (10 XP)
    // so total XP for the linked activity equals 20 XP (challenge day rate), never 30 XP.
    for (final hid in linkedHabitIds) {
      if (hasAwarded('habit:$hid:$dk')) {
        final topUp = (AppConstants.xpChallengeDay - AppConstants.xpDailyHabit)
            .clamp(0, AppConstants.xpChallengeDay);
        return claimXP(cKey, topUp);
      }
    }
    return claimXP(cKey, AppConstants.xpChallengeDay);
  }

  Future<int> claimTrackerXP({
    required String trackerId,
    required DateTime date,
    List<String> linkedHabitIds = const [],
    List<String> linkedChallengeIds = const [],
  }) async {
    final dk = dateKey(date);
    final tKey = 'tracker:$trackerId:$dk';
    if (hasAwarded(tKey)) return 0;

    for (final hid in linkedHabitIds) {
      if (hasAwarded('habit:$hid:$dk')) {
        await _ledgerBox.put(tKey, {'xp': 0, 'linkedToHabit': hid});
        return 0;
      }
    }
    for (final cid in linkedChallengeIds) {
      if (hasAwarded('challenge:$cid:$dk')) {
        await _ledgerBox.put(tKey, {'xp': 0, 'linkedToChallenge': cid});
        return 0;
      }
    }
    return claimXP(tKey, AppConstants.xpTrackerEntry);
  }

  Map<String, dynamic> exportLedger() {
    final map = <String, dynamic>{};
    for (final key in _ledgerBox.keys) {
      map[key.toString()] = _ledgerBox.get(key);
    }
    return map;
  }

  Future<void> importLedger(Map<String, dynamic> data) async {
    for (final entry in data.entries) {
      if (!_ledgerBox.containsKey(entry.key)) {
        await _ledgerBox.put(entry.key, entry.value);
      }
    }
  }
}
