import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import '../services/user_service.dart';

class UserProvider extends ChangeNotifier {
  final UserService _service;
  UserModel? _currentUser;

  final StreamController<String> _rankUpController =
      StreamController<String>.broadcast();

  Stream<String> get onRankUp => _rankUpController.stream;

  UserProvider(this._service) {
    _loadUser();
  }

  UserModel? get currentUser => _currentUser;
  UserModel? get user => _currentUser;

  String get displayName => _currentUser?.name ?? 'Explorer';
  String get rankName => _currentUser?.rankName ?? 'Bronze';
  int get xp => _currentUser?.xp ?? 0;
  int get level => _currentUser?.level ?? 1;
  double get rankProgress => _currentUser?.rankProgress ?? 0.0;
  String get nextRank => _currentUser?.nextRankName ?? 'Silver';

  Future<void> _loadUser() async {
    _currentUser = await _service.getOrCreateUser();
    notifyListeners();
  }

  /// Adds lifetime XP and returns true if rank or level increased.
  Future<bool> addXP(int amount) async {
    if (amount <= 0) return false;
    if (_currentUser == null) await _loadUser();
    final result = await _service.addXP(amount);
    _currentUser = result.user;
    notifyListeners();
    if (result.newRank != null) {
      _rankUpController.add(result.newRank!);
    }
    return result.newRank != null || result.leveledUp;
  }

  Future<void> updateProfile({
    String? name,
    String? email,
    String? avatarId,
    String? profileBio,
    String? backgroundColorHex,
    Map<String, String>? avatarConfig,
  }) async {
    final updated = await _service.updateProfile(
      name: name,
      email: email,
      avatarId: avatarId,
      profileBio: profileBio,
      backgroundColorHex: backgroundColorHex,
      avatarConfig: avatarConfig,
    );
    _currentUser = updated;
    notifyListeners();
  }

  Future<void> setCloudAccount({
    required String uid,
    required String name,
    required String email,
  }) async {
    final base = _currentUser ?? await _service.getOrCreateUser();
    final updated = base.copyWith(
      id: uid,
      name: name.isNotEmpty ? name : base.name,
      email: email,
      isCloudAccount: true,
      lastActiveAt: DateTime.now(),
    );
    await _service.saveUser(updated);
    _currentUser = updated;
    notifyListeners();
  }

  Future<void> mergeFromCloud(UserModel cloudUser) async {
    final local = _currentUser ?? await _service.getOrCreateUser();
    final mergedXp = cloudUser.xp > local.xp ? cloudUser.xp : local.xp;
    final mergedLevel =
        cloudUser.level > local.level ? cloudUser.level : local.level;
    final mergedPinned = cloudUser.pinnedBadgeIds.isNotEmpty
        ? cloudUser.pinnedBadgeIds
        : local.pinnedBadgeIds;
    final mergedCollectibles = <String>{
      ...local.unlockedCollectibleIds,
      ...cloudUser.unlockedCollectibleIds,
    }.toList();
    final mergedRanks = <String>{
      ...local.rankHistory,
      ...cloudUser.rankHistory,
    }.toList();

    final merged = local.copyWith(
      id: cloudUser.id,
      name: cloudUser.name.isNotEmpty ? cloudUser.name : local.name,
      email: cloudUser.email.isNotEmpty ? cloudUser.email : local.email,
      avatarId: cloudUser.avatarId,
      xp: mergedXp,
      level: mergedLevel,
      totalHabitsCreated:
          cloudUser.totalHabitsCreated > local.totalHabitsCreated
              ? cloudUser.totalHabitsCreated
              : local.totalHabitsCreated,
      totalHabitsCompleted:
          cloudUser.totalHabitsCompleted > local.totalHabitsCompleted
              ? cloudUser.totalHabitsCompleted
              : local.totalHabitsCompleted,
      totalChallengesCompleted:
          cloudUser.totalChallengesCompleted > local.totalChallengesCompleted
              ? cloudUser.totalChallengesCompleted
              : local.totalChallengesCompleted,
      longestStreak: cloudUser.longestStreak > local.longestStreak
          ? cloudUser.longestStreak
          : local.longestStreak,
      totalGardenPlants: cloudUser.totalGardenPlants > local.totalGardenPlants
          ? cloudUser.totalGardenPlants
          : local.totalGardenPlants,
      profileBio: cloudUser.profileBio,
      backgroundColorHex: cloudUser.backgroundColorHex,
      pinnedBadgeIds: mergedPinned,
      unlockedCollectibleIds: mergedCollectibles,
      avatarConfig: cloudUser.avatarConfig.isNotEmpty
          ? cloudUser.avatarConfig
          : local.avatarConfig,
      rankHistory: mergedRanks,
      isCloudAccount: true,
    );
    await _service.saveUser(merged);
    _currentUser = merged;
    notifyListeners();
  }

  Future<void> incrementHabitsCreated() async {
    await _service.incrementStat(habitsCreated: 1);
    _currentUser = _service.getUser();
    notifyListeners();
  }

  Future<void> incrementHabitsCompleted() async {
    await _service.incrementStat(habitsCompleted: 1);
    _currentUser = _service.getUser();
    notifyListeners();
  }

  Future<void> incrementChallengesCompleted() async {
    await _service.incrementStat(challengesCompleted: 1);
    _currentUser = _service.getUser();
    notifyListeners();
  }

  Future<void> updateLongestStreak(int streak) async {
    await _service.incrementStat(longestStreak: streak);
    _currentUser = _service.getUser();
    notifyListeners();
  }

  Future<void> togglePinBadge(String badgeId) async {
    if (_currentUser == null) return;
    final pinned = List<String>.from(_currentUser!.pinnedBadgeIds);
    if (pinned.contains(badgeId)) {
      pinned.remove(badgeId);
    } else {
      if (pinned.length >= 3) pinned.removeAt(0);
      pinned.add(badgeId);
    }
    _currentUser = _currentUser!.copyWith(pinnedBadgeIds: pinned);
    await _service.saveUser(_currentUser!);
    notifyListeners();
  }

  Future<void> signOutToGuest() async {
    if (_currentUser == null) return;
    _currentUser = _currentUser!.copyWith(
      isCloudAccount: false,
      email: '',
    );
    await _service.saveUser(_currentUser!);
    notifyListeners();
  }

  Future<void> resetLocalAccount() async {
    final fresh = UserModel(
      id: 'local_user',
      name: 'Explorer',
      joinedAt: DateTime.now(),
      lastActiveAt: DateTime.now(),
    );
    await _service.saveUser(fresh);
    _currentUser = fresh;
    notifyListeners();
  }

  Future<void> refresh() async => _loadUser();

  @override
  void dispose() {
    _rankUpController.close();
    super.dispose();
  }
}
