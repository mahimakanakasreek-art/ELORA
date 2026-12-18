import 'package:hive/hive.dart';

part 'garden_plant_model.g.dart';

@HiveType(typeId: 7)
enum PlantType {
  // Flowers
  @HiveField(0)
  rose,
  @HiveField(1)
  tulip,
  @HiveField(2)
  lavender,
  @HiveField(3)
  lily,
  @HiveField(4)
  sunflower,
  @HiveField(5)
  orchid,
  @HiveField(6)
  daisy,
  @HiveField(7)
  jasmine,
  @HiveField(8)
  cherryBlossom,
  @HiveField(9)
  hydrangea,
  // Trees
  @HiveField(10)
  mapleTree,
  @HiveField(11)
  oakTree,
  @HiveField(12)
  bonsai,
  @HiveField(13)
  willowTree,
  @HiveField(14)
  bamboo,
  @HiveField(15)
  palmTree,
  @HiveField(16)
  fantasyTree,
  @HiveField(17)
  glowingTree,
  @HiveField(18)
  pineTree,
  @HiveField(19)
  jacarandaTree,
}

@HiveType(typeId: 8)
enum GrowthStage {
  @HiveField(0)
  seed,
  @HiveField(1)
  sprout,
  @HiveField(2)
  growing,
  @HiveField(3)
  blooming,
  @HiveField(4)
  fullyGrown,
}

@HiveType(typeId: 9)
class GardenPlantModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  PlantType type;

  @HiveField(2)
  GrowthStage growthStage;

  @HiveField(3)
  int growthProgress; // 0-100

  @HiveField(4)
  int slotIndex;

  @HiveField(5)
  DateTime plantedAt;

  @HiveField(6)
  String colorVariant;

  @HiveField(7)
  bool isRare;

  @HiveField(8)
  String? unlockedBy;

  @HiveField(9)
  String spaceId;

  @HiveField(10)
  double scale;

  GardenPlantModel({
    required this.id,
    required this.type,
    this.growthStage = GrowthStage.seed,
    this.growthProgress = 0,
    required this.slotIndex,
    DateTime? plantedAt,
    this.colorVariant = 'natural',
    this.isRare = false,
    this.unlockedBy,
    this.spaceId = 'main_garden',
    this.scale = 1.0,
  }) : plantedAt = plantedAt ?? DateTime.now();

  void addGrowth(int amount) {
    if (amount <= 0) return;
    growthProgress = (growthProgress + amount).clamp(0, 100);
    _updateStage();
    if (isInBox) save();
  }

  void _updateStage() {
    if (growthProgress < 20) {
      growthStage = GrowthStage.seed;
    } else if (growthProgress < 40) {
      growthStage = GrowthStage.sprout;
    } else if (growthProgress < 65) {
      growthStage = GrowthStage.growing;
    } else if (growthProgress < 90) {
      growthStage = GrowthStage.blooming;
    } else {
      growthStage = GrowthStage.fullyGrown;
    }
  }

  bool get isTree => type.index >= PlantType.mapleTree.index;

  String get emoji {
    if (growthStage == GrowthStage.seed) return '🌰';
    if (growthStage == GrowthStage.sprout) return '🌱';
    if (growthStage == GrowthStage.growing && !isTree) return '🌿';

    switch (type) {
      case PlantType.rose:
        return colorVariant == 'white' ? '🪷' : '🌹';
      case PlantType.tulip:
        return '🌷';
      case PlantType.lavender:
        return '🪻';
      case PlantType.lily:
        return '🪷';
      case PlantType.sunflower:
        return '🌻';
      case PlantType.orchid:
        return '🌺';
      case PlantType.daisy:
        return '🌼';
      case PlantType.jasmine:
        return '🤍';
      case PlantType.cherryBlossom:
        return '🌸';
      case PlantType.hydrangea:
        return '💐';
      case PlantType.mapleTree:
        return '🍁';
      case PlantType.oakTree:
        return '🌳';
      case PlantType.bonsai:
        return '🪴';
      case PlantType.willowTree:
        return '🌿';
      case PlantType.bamboo:
        return '🎍';
      case PlantType.palmTree:
        return '🌴';
      case PlantType.fantasyTree:
        return '🌲';
      case PlantType.glowingTree:
        return '✨';
      case PlantType.pineTree:
        return '🌲';
      case PlantType.jacarandaTree:
        return '🪻';
    }
  }

  String get fullEmoji {
    switch (type) {
      case PlantType.rose:
        return '🌹';
      case PlantType.tulip:
        return '🌷';
      case PlantType.lavender:
        return '🪻';
      case PlantType.lily:
        return '🪷';
      case PlantType.sunflower:
        return '🌻';
      case PlantType.orchid:
        return '🌺';
      case PlantType.daisy:
        return '🌼';
      case PlantType.jasmine:
        return '🤍';
      case PlantType.cherryBlossom:
        return '🌸';
      case PlantType.hydrangea:
        return '💐';
      case PlantType.mapleTree:
        return '🍁';
      case PlantType.oakTree:
        return '🌳';
      case PlantType.bonsai:
        return '🪴';
      case PlantType.willowTree:
        return '🌿';
      case PlantType.bamboo:
        return '🎍';
      case PlantType.palmTree:
        return '🌴';
      case PlantType.fantasyTree:
        return '🌲';
      case PlantType.glowingTree:
        return '✨';
      case PlantType.pineTree:
        return '🌲';
      case PlantType.jacarandaTree:
        return '🪻';
    }
  }

  String get displayName {
    switch (type) {
      case PlantType.rose:
        return 'Rose';
      case PlantType.tulip:
        return 'Tulip';
      case PlantType.lavender:
        return 'Lavender';
      case PlantType.lily:
        return 'Lily';
      case PlantType.sunflower:
        return 'Sunflower';
      case PlantType.orchid:
        return 'Orchid';
      case PlantType.daisy:
        return 'Daisy';
      case PlantType.jasmine:
        return 'Jasmine';
      case PlantType.cherryBlossom:
        return 'Cherry Blossom';
      case PlantType.hydrangea:
        return 'Hydrangea';
      case PlantType.mapleTree:
        return 'Maple Tree';
      case PlantType.oakTree:
        return 'Oak Tree';
      case PlantType.bonsai:
        return 'Bonsai';
      case PlantType.willowTree:
        return 'Willow Tree';
      case PlantType.bamboo:
        return 'Bamboo';
      case PlantType.palmTree:
        return 'Palm Tree';
      case PlantType.fantasyTree:
        return 'Fantasy Tree';
      case PlantType.glowingTree:
        return 'Glowing Tree';
      case PlantType.pineTree:
        return 'Pine Tree';
      case PlantType.jacarandaTree:
        return 'Jacaranda Tree';
    }
  }

  String get growthStageLabel {
    switch (growthStage) {
      case GrowthStage.seed:
        return 'Seed';
      case GrowthStage.sprout:
        return 'Sprout';
      case GrowthStage.growing:
        return 'Growing';
      case GrowthStage.blooming:
        return 'Blooming';
      case GrowthStage.fullyGrown:
        return 'Fully Grown';
    }
  }

  static int xpRequirementFor(PlantType t) {
    switch (t) {
      case PlantType.rose:
      case PlantType.tulip:
      case PlantType.daisy:
      case PlantType.sunflower:
        return 0;
      case PlantType.lavender:
      case PlantType.lily:
      case PlantType.jasmine:
        return 150;
      case PlantType.orchid:
      case PlantType.hydrangea:
      case PlantType.bamboo:
        return 350;
      case PlantType.cherryBlossom:
      case PlantType.pineTree:
        return 600;
      case PlantType.mapleTree:
      case PlantType.oakTree:
      case PlantType.palmTree:
        return 1200;
      case PlantType.bonsai:
      case PlantType.willowTree:
        return 2500;
      case PlantType.jacarandaTree:
        return 4000;
      case PlantType.fantasyTree:
        return 7000;
      case PlantType.glowingTree:
        return 12000;
    }
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type.index,
        'growthStage': growthStage.index,
        'growthProgress': growthProgress,
        'slotIndex': slotIndex,
        'plantedAt': plantedAt.toIso8601String(),
        'colorVariant': colorVariant,
        'isRare': isRare,
        'unlockedBy': unlockedBy,
        'spaceId': spaceId,
        'scale': scale,
      };

  factory GardenPlantModel.fromJson(Map<String, dynamic> json) =>
      GardenPlantModel(
        id: json['id'] as String,
        type: PlantType.values[(json['type'] as int?) ?? 0],
        growthStage: GrowthStage.values[(json['growthStage'] as int?) ?? 0],
        growthProgress: (json['growthProgress'] as int?) ?? 0,
        slotIndex: (json['slotIndex'] as int?) ?? 0,
        plantedAt: json['plantedAt'] != null
            ? DateTime.parse(json['plantedAt'] as String)
            : DateTime.now(),
        colorVariant: (json['colorVariant'] as String?) ?? 'natural',
        isRare: (json['isRare'] as bool?) ?? false,
        unlockedBy: json['unlockedBy'] as String?,
        spaceId: (json['spaceId'] as String?) ?? 'main_garden',
        scale: ((json['scale'] as num?) ?? 1.0).toDouble(),
      );
}
