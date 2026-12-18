import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import '../models/collectible_model.dart';
import '../providers/user_provider.dart';
import '../core/constants/app_constants.dart';

class GamificationProvider extends ChangeNotifier {
  Box<CollectibleModel>? _box;
  final UserProvider userProvider;

  GamificationProvider({required this.userProvider}) {
    _initIfOpen();
  }

  void _initIfOpen() {
    if (Hive.isBoxOpen(AppConstants.collectiblesBox)) {
      _box = Hive.box<CollectibleModel>(AppConstants.collectiblesBox);
      _seedDefaults();
    }
  }

  Future<void> init() async {
    if (!Hive.isBoxOpen(AppConstants.collectiblesBox)) {
      _box =
          await Hive.openBox<CollectibleModel>(AppConstants.collectiblesBox);
    } else {
      _box = Hive.box<CollectibleModel>(AppConstants.collectiblesBox);
    }
    _seedDefaults();
    notifyListeners();
  }

  void _seedDefaults() {
    if (_box == null) return;
    for (final c in CollectibleModel.defaultCollectibles()) {
      if (!_box!.containsKey(c.id)) {
        _box!.put(c.id, c);
      }
    }
  }

  List<CollectibleModel> get allCollectibles => _box?.values.toList() ?? [];

  List<CollectibleModel> get unlockedCollectibles =>
      allCollectibles.where((c) => c.isUnlocked).toList();

  List<CollectibleModel> get lockedCollectibles =>
      allCollectibles.where((c) => !c.isUnlocked).toList();

  CollectibleModel? getCollectible(String id) => _box?.get(id);

  int get unlockedCount => unlockedCollectibles.length;
  int get totalCount => allCollectibles.length;

  /// Evaluates unlock conditions; unlocked collectibles are permanent.
  Future<List<CollectibleModel>> checkAndUnlockCollectibles({
    required int totalXP,
    required int streak,
    required int totalHabitsCompleted,
    required String rankName,
    required int challengesCompleted,
    required int fullyGrownPlants,
    int totalHabitsCreated = 0,
    int totalGardenPlants = 0,
    int activeDaysInCurrentMonth = 0,
  }) async {
    final newlyUnlocked = <CollectibleModel>[];
    final rankIdx = AppConstants.rankOrder.indexOf(
      userProvider.user?.baseRankName ?? rankName,
    );

    for (final c in allCollectibles) {
      if (c.isUnlocked) continue;
      bool shouldUnlock = false;

      switch (c.id) {
        case 'growth_crystal':
          shouldUnlock = totalXP >= 100;
          break;
        case 'focus_flame':
          shouldUnlock = streak >= 7;
          break;
        case 'discipline_gem':
          shouldUnlock = streak >= 30;
          break;
        case 'new_horizon':
          shouldUnlock = challengesCompleted >= 1;
          break;
        case 'green_thumb':
          shouldUnlock = fullyGrownPlants >= 1;
          break;
        case 'bronze_heart':
          shouldUnlock = totalHabitsCreated >= 1 || totalHabitsCompleted >= 1;
          break;
        case 'silver_star':
          shouldUnlock = rankIdx >= 1;
          break;
        case 'golden_crown':
          shouldUnlock = rankIdx >= 2;
          break;
        case 'perfect_month':
          shouldUnlock = activeDaysInCurrentMonth >= 25;
          break;
        case 'botanical_sanctuary':
          shouldUnlock = totalGardenPlants >= 6;
          break;
        case 'centurion':
          shouldUnlock = totalHabitsCompleted >= 100;
          break;
        case 'mythic_ascendant':
          shouldUnlock = rankIdx >= 9;
          break;
      }

      if (shouldUnlock) {
        c.unlock();
        newlyUnlocked.add(c);
      }
    }

    if (newlyUnlocked.isNotEmpty) {
      notifyListeners();
    }
    return newlyUnlocked;
  }

  Future<void> mergeUnlockedFromCloud(List<CollectibleModel> cloudItems) async {
    for (final c in cloudItems) {
      final local = _box?.get(c.id);
      if (local != null && c.isUnlocked && !local.isUnlocked) {
        local.isUnlocked = true;
        local.unlockedAt = c.unlockedAt ?? DateTime.now();
        await local.save();
      }
    }
    notifyListeners();
  }
}
