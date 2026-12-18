import 'package:hive/hive.dart';
import '../core/constants/app_constants.dart';

part 'user_model.g.dart';

@HiveType(typeId: 4)
class UserModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  String email;

  @HiveField(3)
  String avatarId; // 'avatar_1' .. 'avatar_14' or ''

  @HiveField(4)
  int xp;

  @HiveField(5)
  int level;

  @HiveField(6)
  DateTime joinedAt;

  @HiveField(7)
  DateTime lastActiveAt;

  @HiveField(8)
  int totalHabitsCreated;

  @HiveField(9)
  int totalChallengesCompleted;

  @HiveField(10)
  int longestStreak;

  @HiveField(11)
  int totalGardenPlants;

  @HiveField(12)
  int totalHabitsCompleted;

  @HiveField(13)
  String profileBio;

  @HiveField(14)
  String backgroundColorHex;

  @HiveField(15)
  List<String> pinnedBadgeIds;

  @HiveField(16)
  List<String> unlockedCollectibleIds;

  @HiveField(17)
  Map<String, String> avatarConfig;

  @HiveField(18)
  List<String> rankHistory;

  @HiveField(19)
  bool isCloudAccount;

  UserModel({
    required this.id,
    required this.name,
    this.email = '',
    this.avatarId = 'avatar_1',
    this.xp = 0,
    this.level = 1,
    DateTime? joinedAt,
    DateTime? lastActiveAt,
    this.totalHabitsCreated = 0,
    this.totalChallengesCompleted = 0,
    this.longestStreak = 0,
    this.totalGardenPlants = 0,
    this.totalHabitsCompleted = 0,
    this.profileBio = 'Becoming better every day.',
    this.backgroundColorHex = '1B4332',
    List<String>? pinnedBadgeIds,
    List<String>? unlockedCollectibleIds,
    Map<String, String>? avatarConfig,
    List<String>? rankHistory,
    this.isCloudAccount = false,
  })  : joinedAt = joinedAt ?? DateTime.now(),
        lastActiveAt = lastActiveAt ?? DateTime.now(),
        pinnedBadgeIds = pinnedBadgeIds ?? [],
        unlockedCollectibleIds = unlockedCollectibleIds ?? [],
        avatarConfig = avatarConfig ??
            {
              'skinTone': 'medium',
              'hairStyle': 'natural',
              'hairColor': 'espresso',
              'outfit': 'casual',
              'glasses': 'none',
              'cap': 'none',
              'headphones': 'none',
              'accessory': 'none',
              'background': 'sage',
            },
        rankHistory = rankHistory ?? ['Bronze'];

  String get rankName {
    final ranks = AppConstants.rankOrder;
    final thresholds = AppConstants.rankThresholds;

    String current = ranks.first;
    for (final rank in ranks) {
      if (xp >= (thresholds[rank] ?? 0)) {
        current = rank;
      } else {
        break;
      }
    }
    if (current == 'Infinite Ascension') {
      final extra = xp - (thresholds['Infinite Ascension'] ?? 100000);
      final tier = (extra ~/ 25000) + 1;
      if (tier > 1) return 'Infinite Ascension Tier $tier';
    }
    return current;
  }

  String get baseRankName {
    final ranks = AppConstants.rankOrder;
    final thresholds = AppConstants.rankThresholds;
    String current = ranks.first;
    for (final rank in ranks) {
      if (xp >= (thresholds[rank] ?? 0)) current = rank;
    }
    return current;
  }

  static int xpRequiredForLevel(int lvl) => (lvl - 1) * (lvl - 1) * 50;

  int get calculatedLevel {
    int lvl = 1;
    while (xp >= xpRequiredForLevel(lvl + 1)) {
      lvl++;
    }
    return lvl;
  }

  int get xpForCurrentLevel => xpRequiredForLevel(level);
  int get xpForNextLevel => xpRequiredForLevel(level + 1);
  int get xpProgress => (xp - xpForCurrentLevel).clamp(0, xpNeeded);
  int get xpNeeded => (xpForNextLevel - xpForCurrentLevel).clamp(1, 1000000);

  int get xpForCurrentRank =>
      AppConstants.rankThresholds[baseRankName] ?? 0;

  int get xpForNextRank {
    final ranks = AppConstants.rankOrder;
    final currentIndex = ranks.indexOf(baseRankName);
    if (currentIndex >= ranks.length - 1) {
      final base = AppConstants.rankThresholds['Infinite Ascension'] ?? 100000;
      final extra = xp - base;
      final nextTier = (extra ~/ 25000) + 1;
      return base + nextTier * 25000;
    }
    return AppConstants.rankThresholds[ranks[currentIndex + 1]] ?? xp;
  }

  String get nextRankName {
    final ranks = AppConstants.rankOrder;
    final currentIndex = ranks.indexOf(baseRankName);
    if (currentIndex >= ranks.length - 1) {
      final base = AppConstants.rankThresholds['Infinite Ascension'] ?? 100000;
      final nextTier = ((xp - base) ~/ 25000) + 2;
      return 'Infinite Ascension Tier $nextTier';
    }
    return ranks[currentIndex + 1];
  }

  double get rankProgress {
    final current = xpForCurrentRank;
    final next = xpForNextRank;
    if (next <= current) return 1.0;
    return ((xp - current) / (next - current)).clamp(0.0, 1.0);
  }

  int get xpToNextRank => (xpForNextRank - xp).clamp(0, xpForNextRank);

  /// Lifetime XP is strictly monotonic (never reduces).
  UserModel addXP(int amount) {
    if (amount <= 0) return this;
    final oldRank = rankName;
    final newXp = xp + amount;
    int newLvl = level;
    while (newXp >= xpRequiredForLevel(newLvl + 1)) {
      newLvl++;
    }
    final updated = copyWith(
      xp: newXp,
      level: newLvl,
      lastActiveAt: DateTime.now(),
    );
    final newRank = updated.rankName;
    if (newRank != oldRank && !updated.rankHistory.contains(newRank)) {
      updated.rankHistory = [...updated.rankHistory, newRank];
    }
    return updated;
  }

  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    String? avatarId,
    int? xp,
    int? level,
    DateTime? joinedAt,
    DateTime? lastActiveAt,
    int? totalHabitsCreated,
    int? totalChallengesCompleted,
    int? longestStreak,
    int? totalGardenPlants,
    int? totalHabitsCompleted,
    String? profileBio,
    String? backgroundColorHex,
    List<String>? pinnedBadgeIds,
    List<String>? unlockedCollectibleIds,
    Map<String, String>? avatarConfig,
    List<String>? rankHistory,
    bool? isCloudAccount,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      avatarId: avatarId ?? this.avatarId,
      xp: xp ?? this.xp,
      level: level ?? this.level,
      joinedAt: joinedAt ?? this.joinedAt,
      lastActiveAt: lastActiveAt ?? this.lastActiveAt,
      totalHabitsCreated: totalHabitsCreated ?? this.totalHabitsCreated,
      totalChallengesCompleted:
          totalChallengesCompleted ?? this.totalChallengesCompleted,
      longestStreak: longestStreak ?? this.longestStreak,
      totalGardenPlants: totalGardenPlants ?? this.totalGardenPlants,
      totalHabitsCompleted: totalHabitsCompleted ?? this.totalHabitsCompleted,
      profileBio: profileBio ?? this.profileBio,
      backgroundColorHex: backgroundColorHex ?? this.backgroundColorHex,
      pinnedBadgeIds: pinnedBadgeIds ?? List.from(this.pinnedBadgeIds),
      unlockedCollectibleIds:
          unlockedCollectibleIds ?? List.from(this.unlockedCollectibleIds),
      avatarConfig: avatarConfig ?? Map.from(this.avatarConfig),
      rankHistory: rankHistory ?? List.from(this.rankHistory),
      isCloudAccount: isCloudAccount ?? this.isCloudAccount,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'avatarId': avatarId,
        'xp': xp,
        'level': level,
        'joinedAt': joinedAt.toIso8601String(),
        'lastActiveAt': lastActiveAt.toIso8601String(),
        'totalHabitsCreated': totalHabitsCreated,
        'totalChallengesCompleted': totalChallengesCompleted,
        'longestStreak': longestStreak,
        'totalGardenPlants': totalGardenPlants,
        'totalHabitsCompleted': totalHabitsCompleted,
        'profileBio': profileBio,
        'backgroundColorHex': backgroundColorHex,
        'pinnedBadgeIds': pinnedBadgeIds,
        'unlockedCollectibleIds': unlockedCollectibleIds,
        'avatarConfig': avatarConfig,
        'rankHistory': rankHistory,
        'isCloudAccount': isCloudAccount,
      };

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        id: json['id'] as String,
        name: (json['name'] as String?) ?? 'Explorer',
        email: (json['email'] as String?) ?? '',
        avatarId: (json['avatarId'] as String?) ?? 'avatar_1',
        xp: (json['xp'] as int?) ?? 0,
        level: (json['level'] as int?) ?? 1,
        joinedAt: json['joinedAt'] != null
            ? DateTime.parse(json['joinedAt'] as String)
            : DateTime.now(),
        lastActiveAt: json['lastActiveAt'] != null
            ? DateTime.parse(json['lastActiveAt'] as String)
            : DateTime.now(),
        totalHabitsCreated: (json['totalHabitsCreated'] as int?) ?? 0,
        totalChallengesCompleted:
            (json['totalChallengesCompleted'] as int?) ?? 0,
        longestStreak: (json['longestStreak'] as int?) ?? 0,
        totalGardenPlants: (json['totalGardenPlants'] as int?) ?? 0,
        totalHabitsCompleted: (json['totalHabitsCompleted'] as int?) ?? 0,
        profileBio:
            (json['profileBio'] as String?) ?? 'Becoming better every day.',
        backgroundColorHex:
            (json['backgroundColorHex'] as String?) ?? '1B4332',
        pinnedBadgeIds:
            ((json['pinnedBadgeIds'] as List?) ?? []).cast<String>(),
        unlockedCollectibleIds:
            ((json['unlockedCollectibleIds'] as List?) ?? []).cast<String>(),
        avatarConfig: ((json['avatarConfig'] as Map?) ?? {})
            .map((k, v) => MapEntry(k.toString(), v.toString())),
        rankHistory:
            ((json['rankHistory'] as List?) ?? ['Bronze']).cast<String>(),
        isCloudAccount: (json['isCloudAccount'] as bool?) ?? false,
      );
}
