import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';
import '../models/challenge_model.dart';
import '../services/xp_ledger_service.dart';
import '../core/constants/app_constants.dart';

class ChallengeProvider extends ChangeNotifier {
  Box<ChallengeModel>? _box;
  final XpLedgerService _ledger;
  List<ChallengeModel> _challenges = [];

  ChallengeProvider([XpLedgerService? ledger])
      : _ledger = ledger ?? XpLedgerService() {
    _loadSyncIfOpen();
  }

  void _loadSyncIfOpen() {
    if (Hive.isBoxOpen(AppConstants.challengesBox)) {
      _box = Hive.box<ChallengeModel>(AppConstants.challengesBox);
      _challenges = _box!.values.toList();
    }
  }

  Future<void> init() async {
    if (!Hive.isBoxOpen(AppConstants.challengesBox)) {
      _box = await Hive.openBox<ChallengeModel>(AppConstants.challengesBox);
    } else {
      _box = Hive.box<ChallengeModel>(AppConstants.challengesBox);
    }
    _challenges = _box!.values.toList();
    notifyListeners();
  }

  List<ChallengeModel> get challenges => List.unmodifiable(_challenges);

  List<ChallengeModel> get activeChallenges =>
      _challenges.where((c) => c.isCurrentlyActive || (c.isPaused && !c.isCompleted && !c.isUpcoming)).toList();

  List<ChallengeModel> get runningChallenges =>
      _challenges.where((c) => c.isCurrentlyActive).toList();

  List<ChallengeModel> get upcomingChallenges =>
      _challenges.where((c) => c.isUpcoming && !c.isCompleted).toList();

  List<ChallengeModel> get completedChallenges =>
      _challenges.where((c) => c.isCompleted).toList();

  ChallengeModel? getById(String id) {
    try {
      return _challenges.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<ChallengeModel> addChallenge(ChallengeModel challenge) async {
    if (challenge.id.isEmpty) {
      challenge.id = const Uuid().v4();
    }
    await _box?.put(challenge.id, challenge);
    _challenges = _box?.values.toList() ?? [];
    notifyListeners();
    return challenge;
  }

  Future<void> updateChallenge(ChallengeModel challenge) async {
    await _box?.put(challenge.id, challenge);
    _challenges = _box?.values.toList() ?? [];
    notifyListeners();
  }

  Future<void> deleteChallenge(String id) async {
    await _box?.delete(id);
    _challenges = _box?.values.toList() ?? [];
    notifyListeners();
  }

  Future<void> pauseChallenge(String id) async {
    final c = getById(id);
    if (c != null) {
      c.isPaused = true;
      await c.save();
      _challenges = _box?.values.toList() ?? [];
      notifyListeners();
    }
  }

  Future<void> resumeChallenge(String id) async {
    final c = getById(id);
    if (c != null) {
      c.isPaused = false;
      c.isActive = true;
      await c.save();
      _challenges = _box?.values.toList() ?? [];
      notifyListeners();
    }
  }

  Future<int> completeWholeChallenge(String id) async {
    final c = getById(id);
    if (c == null) return 0;
    c.isMarkedCompleted = true;
    await c.save();
    _challenges = _box?.values.toList() ?? [];
    notifyListeners();
    return _ledger.claimXP(
      'challenge_finish:${c.id}',
      AppConstants.xpMonthlyChallenge,
    );
  }

  /// Marks today complete and returns XP earned (0 if un-toggled or already rewarded).
  Future<int> toggleTodayComplete(
    String id, {
    List<String> linkedHabitIds = const [],
  }) async {
    final c = getById(id);
    if (c == null) return 0;
    final today = DateTime.now();
    if (c.isCompletedOnDate(today)) {
      c.markComplete(today, completed: false);
      _challenges = _box?.values.toList() ?? [];
      notifyListeners();
      return 0;
    } else {
      c.markComplete(today, completed: true);
      _challenges = _box?.values.toList() ?? [];
      notifyListeners();
      int earned = await _ledger.claimChallengeDayXP(
        challengeId: c.id,
        date: today,
        linkedHabitIds: linkedHabitIds,
      );
      if (c.isCompleted) {
        earned += await _ledger.claimXP(
          'challenge_finish:${c.id}',
          AppConstants.xpMonthlyChallenge,
        );
      }
      return earned;
    }
  }

  Future<void> replaceAllFromCloud(List<ChallengeModel> items) async {
    for (final item in items) {
      await _box?.put(item.id, item);
    }
    _challenges = _box?.values.toList() ?? [];
    notifyListeners();
  }

  static List<ChallengeModel> get templates {
    final now = DateTime.now();
    return [
      ChallengeModel(
        id: '',
        name: '30-Day Fitness Sprint',
        description: 'Move your body intentionally for at least 30 minutes every day.',
        category: 'Fitness',
        startDate: now,
        endDate: now.add(const Duration(days: 29)),
        dailyTarget: 30,
        unit: 'minutes',
        frequency: 'daily',
        emoji: '💪',
        colorHex: '1B4332',
      ),
      ChallengeModel(
        id: '',
        name: '100 Days of Code',
        description: 'Build, learn, or practice programming for an hour daily.',
        category: 'Coding',
        startDate: now,
        endDate: now.add(const Duration(days: 99)),
        dailyTarget: 60,
        unit: 'minutes',
        frequency: 'daily',
        emoji: '💻',
        colorHex: '3E6B89',
      ),
      ChallengeModel(
        id: '',
        name: '21-Day Reading Habit',
        description: 'Read 20 meaningful pages each day to expand your perspective.',
        category: 'Reading',
        startDate: now,
        endDate: now.add(const Duration(days: 20)),
        dailyTarget: 20,
        unit: 'pages',
        frequency: 'daily',
        emoji: '📚',
        colorHex: '2D6A4F',
      ),
      ChallengeModel(
        id: '',
        name: '7-Day Digital Detox',
        description: 'Keep recreational screen time minimal and reclaim calm evenings.',
        category: 'Digital Detox',
        startDate: now,
        endDate: now.add(const Duration(days: 6)),
        dailyTarget: 1,
        unit: 'day',
        frequency: 'daily',
        emoji: '🌿',
        colorHex: '795548',
      ),
      ChallengeModel(
        id: '',
        name: '30-Day Mindfulness & Growth',
        description: 'Ten minutes of stillness, breathing, or reflection daily.',
        category: 'Self-improvement',
        startDate: now,
        endDate: now.add(const Duration(days: 29)),
        dailyTarget: 10,
        unit: 'minutes',
        frequency: 'daily',
        emoji: '🧘',
        colorHex: '6B4E9B',
      ),
    ];
  }
}
