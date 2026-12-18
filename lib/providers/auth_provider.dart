import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import '../models/habit_model.dart';
import '../models/challenge_model.dart';
import '../models/tracker_model.dart';
import '../models/garden_plant_model.dart';
import '../models/garden_space_model.dart';
import '../models/collectible_model.dart';
import '../services/auth_service.dart';
import '../services/sync_service.dart';
import '../services/xp_ledger_service.dart';
import 'user_provider.dart';
import 'habit_provider.dart';
import 'challenge_provider.dart';
import 'tracker_provider.dart';
import 'garden_provider.dart';
import 'gamification_provider.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  final SyncService _syncService = SyncService();

  bool _isLoading = false;
  String? _error;
  SyncStatus _syncStatus = SyncStatus(
    synced: false,
    isLocalOnly: !SyncService.isCloudAvailable,
    message: SyncService.isCloudAvailable
        ? 'Ready to sync'
        : 'Local development mode (Firebase credentials not configured)',
  );

  bool get isLoading => _isLoading;
  String? get error => _error;
  SyncStatus get syncStatus => _syncStatus;
  bool get isFirebaseConfigured => AuthService.isFirebaseAvailable;

  void clearError() {
    _error = null;
    notifyListeners();
  }

  Future<bool> signUp({
    required String name,
    required String email,
    required String password,
    required UserProvider userProvider,
  }) async {
    _setLoading(true);
    final res = await _authService.signUpWithEmail(
      name: name,
      email: email,
      password: password,
    );
    if (!res.success) {
      _error = res.error;
      _setLoading(false);
      return false;
    }

    await userProvider.setCloudAccount(
      uid: res.uid ?? 'local_user',
      name: res.name ?? name,
      email: res.email ?? email,
    );
    if (res.isLocalMode) {
      _syncStatus = const SyncStatus(
        synced: false,
        isLocalOnly: true,
        message: 'Signed up in local mode (configure Firebase to enable cloud sync).',
      );
    }
    _setLoading(false);
    return true;
  }

  Future<bool> signIn({
    required String email,
    required String password,
    required UserProvider userProvider,
    required HabitProvider habitProvider,
    required ChallengeProvider challengeProvider,
    required TrackerProvider trackerProvider,
    required GardenProvider gardenProvider,
    required GamificationProvider gamificationProvider,
  }) async {
    _setLoading(true);
    final res = await _authService.signInWithEmail(
      email: email,
      password: password,
    );
    if (!res.success) {
      _error = res.error;
      _setLoading(false);
      return false;
    }

    await userProvider.setCloudAccount(
      uid: res.uid ?? 'local_user',
      name: res.name ?? userProvider.displayName,
      email: res.email ?? email,
    );

    if (!res.isLocalMode && res.uid != null) {
      await _restoreFromCloud(
        uid: res.uid!,
        userProvider: userProvider,
        habitProvider: habitProvider,
        challengeProvider: challengeProvider,
        trackerProvider: trackerProvider,
        gardenProvider: gardenProvider,
        gamificationProvider: gamificationProvider,
      );
    }

    _setLoading(false);
    return true;
  }

  Future<bool> signInWithGoogle({
    required UserProvider userProvider,
    required HabitProvider habitProvider,
    required ChallengeProvider challengeProvider,
    required TrackerProvider trackerProvider,
    required GardenProvider gardenProvider,
    required GamificationProvider gamificationProvider,
  }) async {
    _setLoading(true);
    final res = await _authService.signInWithGoogle();
    if (!res.success) {
      _error = res.error;
      _setLoading(false);
      return false;
    }

    await userProvider.setCloudAccount(
      uid: res.uid ?? 'local_user',
      name: res.name ?? userProvider.displayName,
      email: res.email ?? '',
    );

    if (res.uid != null && !res.isLocalMode) {
      await _restoreFromCloud(
        uid: res.uid!,
        userProvider: userProvider,
        habitProvider: habitProvider,
        challengeProvider: challengeProvider,
        trackerProvider: trackerProvider,
        gardenProvider: gardenProvider,
        gamificationProvider: gamificationProvider,
      );
    }

    _setLoading(false);
    return true;
  }

  Future<void> syncNow({
    required UserProvider userProvider,
    required HabitProvider habitProvider,
    required ChallengeProvider challengeProvider,
    required TrackerProvider trackerProvider,
    required GardenProvider gardenProvider,
    required GamificationProvider gamificationProvider,
  }) async {
    final user = userProvider.user;
    if (user == null) return;
    _setLoading(true);
    _syncStatus = await _syncService.pushAll(
      uid: user.id,
      user: user,
      habits: habitProvider.allHabits,
      challenges: challengeProvider.challenges,
      trackers: trackerProvider.trackers,
      plants: gardenProvider.allPlants,
      spaces: gardenProvider.spaces,
      collectibles: gamificationProvider.allCollectibles,
      xpLedger: XpLedgerService().exportLedger(),
    );
    _setLoading(false);
  }

  Future<void> _restoreFromCloud({
    required String uid,
    required UserProvider userProvider,
    required HabitProvider habitProvider,
    required ChallengeProvider challengeProvider,
    required TrackerProvider trackerProvider,
    required GardenProvider gardenProvider,
    required GamificationProvider gamificationProvider,
  }) async {
    final snapshot = await _syncService.pullUserSnapshot(uid);
    if (snapshot == null) return;

    if (snapshot['user'] is Map) {
      final cloudUser = UserModel.fromJson(
          Map<String, dynamic>.from(snapshot['user'] as Map));
      await userProvider.mergeFromCloud(cloudUser);
    }

    final habitsList = (snapshot['habits'] as List? ?? [])
        .map((e) => HabitModel.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    if (habitsList.isNotEmpty) {
      await habitProvider.replaceAllFromCloud(habitsList);
    }

    final challengesList = (snapshot['challenges'] as List? ?? [])
        .map((e) =>
            ChallengeModel.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    if (challengesList.isNotEmpty) {
      await challengeProvider.replaceAllFromCloud(challengesList);
    }

    final trackersList = (snapshot['trackers'] as List? ?? [])
        .map((e) => TrackerModel.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    if (trackersList.isNotEmpty) {
      await trackerProvider.replaceAllFromCloud(trackersList);
    }

    final plantsList = (snapshot['plants'] as List? ?? [])
        .map((e) =>
            GardenPlantModel.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    final spacesList = (snapshot['spaces'] as List? ?? [])
        .map((e) =>
            GardenSpaceModel.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    if (plantsList.isNotEmpty || spacesList.isNotEmpty) {
      await gardenProvider.replaceAllFromCloud(
        plants: plantsList,
        spaces: spacesList,
      );
    }

    final collectiblesList = (snapshot['collectibles'] as List? ?? [])
        .map((e) =>
            CollectibleModel.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    if (collectiblesList.isNotEmpty) {
      await gamificationProvider.mergeUnlockedFromCloud(collectiblesList);
    }

    final ledgerMap = snapshot['xpLedger'] as Map? ?? {};
    if (ledgerMap.isNotEmpty) {
      await XpLedgerService()
          .importLedger(Map<String, dynamic>.from(ledgerMap));
    }

    _syncStatus = SyncStatus(
      synced: true,
      lastSyncedAt: DateTime.now(),
      message: 'Restored and synced with cloud',
    );
  }

  Future<bool> changeName(String newName, UserProvider userProvider) async {
    _setLoading(true);
    final res = await _authService.updateDisplayName(newName);
    if (!res.success) {
      _error = res.error;
      _setLoading(false);
      return false;
    }
    await userProvider.updateProfile(name: newName.trim());
    _setLoading(false);
    return true;
  }

  Future<AuthResult> changeEmailWithVerification(String newEmail) async {
    _setLoading(true);
    final res = await _authService.requestEmailChange(newEmail);
    if (!res.success) _error = res.error;
    _setLoading(false);
    return res;
  }

  Future<AuthResult> resetPassword(String email) async {
    _setLoading(true);
    final res = await _authService.sendPasswordReset(email);
    if (!res.success) _error = res.error;
    _setLoading(false);
    return res;
  }

  Future<void> signOut(UserProvider userProvider) async {
    _setLoading(true);
    await _authService.signOut();
    await userProvider.signOutToGuest();
    _setLoading(false);
  }

  Future<AuthResult> deleteAccount(UserProvider userProvider) async {
    _setLoading(true);
    final uid = userProvider.user?.id;
    if (uid != null && userProvider.user?.isCloudAccount == true) {
      await _syncService.deleteUserData(uid);
    }
    final res = await _authService.deleteAccount();
    if (res.success) {
      await userProvider.resetLocalAccount();
    } else {
      _error = res.error;
    }
    _setLoading(false);
    return res;
  }

  void _setLoading(bool v) {
    _isLoading = v;
    notifyListeners();
  }
}
