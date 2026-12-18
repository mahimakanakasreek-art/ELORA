import 'package:hive/hive.dart';

part 'collectible_model.g.dart';

@HiveType(typeId: 10)
class CollectibleModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  String description;

  @HiveField(3)
  String emoji;

  @HiveField(4)
  String rarityLevel; // 'common', 'rare', 'epic', 'legendary'

  @HiveField(5)
  String unlockRequirement;

  @HiveField(6)
  bool isUnlocked;

  @HiveField(7)
  DateTime? unlockedAt;

  @HiveField(8)
  String category; // 'streak', 'xp', 'challenge', 'monthly', 'special'

  CollectibleModel({
    required this.id,
    required this.name,
    required this.description,
    required this.emoji,
    required this.rarityLevel,
    required this.unlockRequirement,
    required this.category,
    this.isUnlocked = false,
    this.unlockedAt,
  });

  void unlock() {
    if (isUnlocked) return;
    isUnlocked = true;
    unlockedAt = DateTime.now();
    if (isInBox) save();
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'emoji': emoji,
        'rarityLevel': rarityLevel,
        'unlockRequirement': unlockRequirement,
        'isUnlocked': isUnlocked,
        'unlockedAt': unlockedAt?.toIso8601String(),
        'category': category,
      };

  factory CollectibleModel.fromJson(Map<String, dynamic> json) =>
      CollectibleModel(
        id: json['id'] as String,
        name: json['name'] as String,
        description: json['description'] as String,
        emoji: json['emoji'] as String,
        rarityLevel: (json['rarityLevel'] as String?) ?? 'common',
        unlockRequirement: json['unlockRequirement'] as String,
        category: (json['category'] as String?) ?? 'special',
        isUnlocked: (json['isUnlocked'] as bool?) ?? false,
        unlockedAt: json['unlockedAt'] != null
            ? DateTime.parse(json['unlockedAt'] as String)
            : null,
      );

  static List<CollectibleModel> defaultCollectibles() => [
        CollectibleModel(
          id: 'growth_crystal',
          name: 'Growth Crystal',
          description: 'A crystalline keepsake formed from your earliest momentum.',
          emoji: '💎',
          rarityLevel: 'common',
          unlockRequirement: 'Earn 100 XP',
          category: 'xp',
        ),
        CollectibleModel(
          id: 'focus_flame',
          name: 'Focus Flame',
          description: 'An inner ember lit by seven consecutive days of discipline.',
          emoji: '🔥',
          rarityLevel: 'rare',
          unlockRequirement: 'Reach a 7-day streak',
          category: 'streak',
        ),
        CollectibleModel(
          id: 'discipline_gem',
          name: 'Discipline Gem',
          description: 'Forged over thirty steady days of showing up.',
          emoji: '🌟',
          rarityLevel: 'epic',
          unlockRequirement: 'Reach a 30-day streak',
          category: 'streak',
        ),
        CollectibleModel(
          id: 'new_horizon',
          name: 'New Horizon',
          description: 'Awarded when you see your first challenge through to completion.',
          emoji: '🌅',
          rarityLevel: 'rare',
          unlockRequirement: 'Complete 1 challenge',
          category: 'challenge',
        ),
        CollectibleModel(
          id: 'green_thumb',
          name: 'Green Thumb',
          description: 'Nurtured a seed all the way to full bloom in your garden.',
          emoji: '🌱',
          rarityLevel: 'common',
          unlockRequirement: 'Grow 1 plant to Fully Grown',
          category: 'special',
        ),
        CollectibleModel(
          id: 'bronze_heart',
          name: 'Bronze Heart',
          description: 'Your journey in ELORA has officially begun.',
          emoji: '🥉',
          rarityLevel: 'common',
          unlockRequirement: 'Create your first habit',
          category: 'xp',
        ),
        CollectibleModel(
          id: 'silver_star',
          name: 'Silver Star',
          description: 'Ascended to Silver rank through steady daily effort.',
          emoji: '⭐',
          rarityLevel: 'common',
          unlockRequirement: 'Reach Silver rank (500 XP)',
          category: 'xp',
        ),
        CollectibleModel(
          id: 'golden_crown',
          name: 'Golden Crown',
          description: 'Reached Gold rank with consistency and focus.',
          emoji: '👑',
          rarityLevel: 'rare',
          unlockRequirement: 'Reach Gold rank (1,500 XP)',
          category: 'xp',
        ),
        CollectibleModel(
          id: 'perfect_month',
          name: 'Perfect Month',
          description: 'Completed 25+ scheduled habit days in a single month.',
          emoji: '🏆',
          rarityLevel: 'epic',
          unlockRequirement: 'Complete 25+ active days in a month',
          category: 'monthly',
        ),
        CollectibleModel(
          id: 'botanical_sanctuary',
          name: 'Botanical Sanctuary',
          description: 'Cultivated 6 flourishing plants inside your garden.',
          emoji: '🌸',
          rarityLevel: 'rare',
          unlockRequirement: 'Plant 6 plants in your garden',
          category: 'special',
        ),
        CollectibleModel(
          id: 'centurion',
          name: 'Centurion',
          description: 'Completed 100 habit check-ins across your journey.',
          emoji: '💯',
          rarityLevel: 'epic',
          unlockRequirement: 'Complete 100 habits total',
          category: 'streak',
        ),
        CollectibleModel(
          id: 'mythic_ascendant',
          name: 'Mythic Ascendant',
          description: 'A legendary relic honoring extraordinary lifelong consistency.',
          emoji: '✨',
          rarityLevel: 'legendary',
          unlockRequirement: 'Reach Mythic rank (75,000 XP)',
          category: 'xp',
        ),
      ];
}
