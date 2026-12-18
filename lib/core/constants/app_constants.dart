class AppConstants {
  AppConstants._();

  // App Info
  static const String appName = 'ELORA';
  static const String appTagline = 'BECOME BETTER EVERY DAY.';
  static const String appVersion = '1.0.0';

  // Asset Paths
  static const String logoPath = 'assets/images/elora_logo.png';

  // Route Names
  static const String routeSplash = '/splash';
  static const String routeAuth = '/auth';
  static const String routeHome = '/home';
  static const String routeHabits = '/habits';
  static const String routeAddHabit = '/habits/add';
  static const String routeEditHabit = '/habits/edit';
  static const String routeChallenges = '/challenges';
  static const String routeAddChallenge = '/challenges/add';
  static const String routeCalendar = '/calendar';
  static const String routeGarden = '/garden';
  static const String routeProfile = '/profile';
  static const String routeSettings = '/settings';
  static const String routeTrackerStudio = '/tracker-studio';
  static const String routeAchievements = '/achievements';
  static const String routeMonthlyRecap = '/monthly-recap';

  // XP Values
  static const int xpDailyHabit = 10;
  static const int xpChallengeDay = 20;
  static const int xpWeeklyGoal = 50;
  static const int xpMonthlyChallenge = 200;
  static const int xpStreakBonus7 = 25;
  static const int xpStreakBonus30 = 100;
  static const int xpTrackerEntry = 10;

  // Rank XP Thresholds
  static const Map<String, int> rankThresholds = {
    'Bronze': 0,
    'Silver': 500,
    'Gold': 1500,
    'Platinum': 3500,
    'Diamond': 7000,
    'Emerald': 12000,
    'Ruby': 20000,
    'Sapphire': 32000,
    'Obsidian': 50000,
    'Mythic': 75000,
    'Infinite Ascension': 100000,
  };

  static const List<String> rankOrder = [
    'Bronze',
    'Silver',
    'Gold',
    'Platinum',
    'Diamond',
    'Emerald',
    'Ruby',
    'Sapphire',
    'Obsidian',
    'Mythic',
    'Infinite Ascension',
  ];

  static const Map<String, int> rankColors = {
    'Bronze': 0xFFCD7F32,
    'Silver': 0xFF9EA5AD,
    'Gold': 0xFFD4A853,
    'Platinum': 0xFF8FB8CA,
    'Diamond': 0xFF56C2E6,
    'Emerald': 0xFF2E9E6B,
    'Ruby': 0xFF9B111E,
    'Sapphire': 0xFF1E56A0,
    'Obsidian': 0xFF3A3A52,
    'Mythic': 0xFF7B2FBE,
    'Infinite Ascension': 0xFF1B4332,
  };

  // Hive Box Names
  static const String habitsBox = 'habits';
  static const String userBox = 'user';
  static const String challengesBox = 'challenges';
  static const String trackersBox = 'trackers';
  static const String gardenBox = 'garden';
  static const String gardenSpacesBox = 'garden_spaces';
  static const String collectiblesBox = 'collectibles';
  static const String xpLedgerBox = 'xp_ledger';
  static const String settingsBox = 'settings';

  // SharedPreferences Keys
  static const String prefThemeName = 'theme_name';
  static const String prefThemeMode = 'theme_mode';
  static const String prefAccentColor = 'accent_color';
  static const String prefFontStyle = 'font_style';
  static const String prefCalendarStyle = 'calendar_style';
  static const String prefWidgetAppearance = 'widget_appearance';
  static const String prefSelectedWidgetTrackerId = 'selected_widget_tracker_id';
  static const String prefNotificationsEnabled = 'notifications_enabled';
  static const String prefDailyDigestTime = 'daily_digest_time';
  static const String prefFirstLaunchDone = 'first_launch_done';

  // Defaults
  static const int defaultHabitTarget = 1;
  static const String defaultHabitEmoji = '🌱';
  static const String defaultHabitColor = '1B4332';

  // Habit Emojis
  static const List<String> habitEmojis = [
    '💧', '🏃', '📚', '💻', '🧘', '🌱', '🎯', '💪', '🍎', '😴',
    '✍️', '🎵', '🎨', '🧠', '🌟', '🔥', '⚡', '🌙', '☀️', '🌈',
    '🏋️', '🚴', '🥗', '🫧', '🎭', '🧩', '🌿', '🍵', '🎻', '📝',
    '🎮', '🏊', '🚶', '🧪', '🌊', '🎤', '🦋', '🌸', '🍃', '⭐',
    '🏔️', '🌅', '🫀', '🧬', '🌻', '🍀', '🎋', '🦁', '🕊️', '🌺',
  ];

  static const List<String> habitUnits = [
    'times', 'minutes', 'hours', 'pages', 'ml', 'liters', 'steps',
    'calories', 'km', 'miles', 'reps', 'sets', '%',
  ];

  static const List<String> challengeCategories = [
    'Fitness',
    'Coding',
    'Reading',
    'Digital Detox',
    'Self-improvement',
    'Mindfulness',
    'Health',
    'Creativity',
    'Productivity',
  ];

  static const List<int> colorPresets = [
    0xFF1B4332,
    0xFF2D6A4F,
    0xFF7D9B76,
    0xFF795548,
    0xFFC4867B,
    0xFF3E6B89,
    0xFF6B4E9B,
    0xFFD4A853,
    0xFF9B111E,
    0xFF2D3436,
    0xFF16A085,
    0xFF5D6D7E,
  ];

  static const List<String> daysOfWeek = [
    'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'
  ];

  static const List<String> gardenStyles = [
    'Forest',
    'Japanese Zen',
    'Tropical',
    'Minimal Modern',
    'Dark Luxury',
    'Fantasy',
    'Seasonal',
  ];
}
