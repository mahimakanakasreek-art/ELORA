import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';
import '../models/user_model.dart';
import '../core/constants/app_constants.dart';

class UserService {
  static Box<UserModel>? _box;
  static const String _currentUserKey = 'current_user';

  static Future<void> init() async {
    if (Hive.isBoxOpen(AppConstants.userBox)) {
      _box = Hive.box<UserModel>(AppConstants.userBox);
    } else {
      _box = await Hive.openBox<UserModel>(AppConstants.userBox);
    }
  }

  Box<UserModel> get _userBox {
    if (_box != null && _box!.isOpen) return _box!;
    if (Hive.isBoxOpen(AppConstants.userBox)) {
      _box = Hive.box<UserModel>(AppConstants.userBox);
      return _box!;
    }
    throw StateError('User box not open');
  }

  UserModel? getUser() {
    return _userBox.get(_currentUserKey) ??
        (_userBox.isNotEmpty ? _userBox.getAt(0) : null);
  }

  Future<UserModel> getOrCreateUser() async {
    final existing = getUser();
    if (existing != null) return existing;

    final newUser = UserModel(
      id: const Uuid().v4(),
      name: 'Explorer',
      joinedAt: DateTime.now(),
      lastActiveAt: DateTime.now(),
    );
    await _userBox.put(_currentUserKey, newUser);
    return newUser;
  }

  Future<void> saveUser(UserModel user) async {
    await _userBox.put(_currentUserKey, user);
  }

  Future<UserModel> updateProfile({
    String? name,
    String? email,
    String? avatarId,
    String? profileBio,
    String? backgroundColorHex,
    Map<String, String>? avatarConfig,
  }) async {
    final user = getUser() ?? await getOrCreateUser();
    final updated = user.copyWith(
      name: name,
      email: email,
      avatarId: avatarId,
      profileBio: profileBio,
      backgroundColorHex: backgroundColorHex,
      avatarConfig: avatarConfig,
      lastActiveAt: DateTime.now(),
    );
    await saveUser(updated);
    return updated;
  }

  /// Adds lifetime XP — cumulative only, never decreases.
  Future<({UserModel user, String? newRank, bool leveledUp})> addXP(
      int amount) async {
    final user = getUser() ?? await getOrCreateUser();
    final oldRank = user.rankName;
    final oldLevel = user.level;
    final updated = user.addXP(amount);
    await saveUser(updated);
    final newRank = updated.rankName != oldRank ? updated.rankName : null;
    final leveledUp = updated.level > oldLevel;
    return (user: updated, newRank: newRank, leveledUp: leveledUp);
  }

  Future<void> incrementStat({
    int habitsCreated = 0,
    int habitsCompleted = 0,
    int challengesCompleted = 0,
    int longestStreak = 0,
    int gardenPlants = 0,
  }) async {
    final user = getUser() ?? await getOrCreateUser();
    final updated = user.copyWith(
      totalHabitsCreated: user.totalHabitsCreated + habitsCreated,
      totalHabitsCompleted: user.totalHabitsCompleted + habitsCompleted,
      totalChallengesCompleted:
          user.totalChallengesCompleted + challengesCompleted,
      longestStreak: longestStreak > user.longestStreak
          ? longestStreak
          : user.longestStreak,
      totalGardenPlants: user.totalGardenPlants + gardenPlants,
    );
    await saveUser(updated);
  }
}
