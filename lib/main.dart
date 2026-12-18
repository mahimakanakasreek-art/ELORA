
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'core/constants/app_constants.dart';
import 'core/theme/theme_provider.dart';
import 'models/habit_model.dart';
import 'models/challenge_model.dart';
import 'models/user_model.dart';
import 'models/tracker_model.dart';
import 'models/garden_plant_model.dart';
import 'models/garden_space_model.dart';
import 'models/collectible_model.dart';
import 'services/habit_service.dart';
import 'services/user_service.dart';
import 'services/xp_ledger_service.dart';
import 'services/notification_service.dart';
import 'providers/habit_provider.dart';
import 'providers/user_provider.dart';
import 'providers/challenge_provider.dart';
import 'providers/tracker_provider.dart';
import 'providers/garden_provider.dart';
import 'providers/gamification_provider.dart';
import 'providers/auth_provider.dart';

Future<void> main() async {
  final widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  // Initialize Firebase gracefully
  try {
    await Firebase.initializeApp();
  } catch (e) {
    debugPrint('Firebase not configured yet (running in local mode): $e');
  }

  // Initialize Hive using platform-specific storage
  await Hive.initFlutter();

  // Register all Hive TypeAdapters
  Hive.registerAdapter(HabitModelAdapter());
  Hive.registerAdapter(HabitTypeAdapter());
  Hive.registerAdapter(HabitFrequencyAdapter());
  Hive.registerAdapter(ChallengeModelAdapter());
  Hive.registerAdapter(UserModelAdapter());
  Hive.registerAdapter(TrackerTypeAdapter());
  Hive.registerAdapter(TrackerModelAdapter());
  Hive.registerAdapter(PlantTypeAdapter());
  Hive.registerAdapter(GrowthStageAdapter());
  Hive.registerAdapter(GardenPlantModelAdapter());
  Hive.registerAdapter(CollectibleModelAdapter());
  Hive.registerAdapter(GardenSpaceModelAdapter());
  Hive.registerAdapter(GardenDecorationItemAdapter());

  // Open Hive boxes and initialize core services
  await HabitService.init();
  await UserService.init();
  await XpLedgerService.init();

  await Hive.openBox<ChallengeModel>(AppConstants.challengesBox);
  await Hive.openBox<TrackerModel>(AppConstants.trackersBox);
  await Hive.openBox<GardenPlantModel>(AppConstants.gardenBox);
  await Hive.openBox<GardenSpaceModel>(AppConstants.gardenSpacesBox);
  await Hive.openBox<CollectibleModel>(AppConstants.collectiblesBox);
  await Hive.openBox(AppConstants.settingsBox);

  await NotificationService.initialize();

  final habitService = HabitService();
  final userService = UserService();
  final xpLedger = XpLedgerService();

  final themeProvider = ThemeProvider();
  await themeProvider.loadFromPreferences();

  final userProvider = UserProvider(userService);
  final habitProvider = HabitProvider(habitService, xpLedger);

  final challengeProvider = ChallengeProvider(xpLedger);
  await challengeProvider.init();

  final trackerProvider = TrackerProvider(xpLedger);
  await trackerProvider.init();

  final gardenProvider = GardenProvider();
  await gardenProvider.init();

  final gamificationProvider =
      GamificationProvider(userProvider: userProvider);
  await gamificationProvider.init();

  final authProvider = AuthProvider();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: themeProvider),
        ChangeNotifierProvider.value(value: userProvider),
        ChangeNotifierProvider.value(value: habitProvider),
        ChangeNotifierProvider.value(value: challengeProvider),
        ChangeNotifierProvider.value(value: trackerProvider),
        ChangeNotifierProvider.value(value: gardenProvider),
        ChangeNotifierProvider.value(value: gamificationProvider),
        ChangeNotifierProvider.value(value: authProvider),
      ],
      child: const EloraApp(),
    ),
  );

  FlutterNativeSplash.remove();
}
