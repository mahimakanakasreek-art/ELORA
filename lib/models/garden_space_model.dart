import 'package:hive/hive.dart';

part 'garden_space_model.g.dart';

@HiveType(typeId: 12)
class GardenDecorationItem {
  @HiveField(0)
  String id;

  @HiveField(1)
  String type; // 'pathway', 'pond', 'fountain', 'bench', 'lantern', 'rock'

  @HiveField(2)
  int slotIndex;

  @HiveField(3)
  double scale;

  GardenDecorationItem({
    required this.id,
    required this.type,
    required this.slotIndex,
    this.scale = 1.0,
  });

  String get emoji {
    switch (type) {
      case 'pathway':
        return '🪨';
      case 'pond':
        return '🪷';
      case 'fountain':
        return '⛲';
      case 'bench':
        return '🪑';
      case 'lantern':
        return '🏮';
      default:
        return '🪨';
    }
  }

  String get label {
    switch (type) {
      case 'pathway':
        return 'Stone Pathway';
      case 'pond':
        return 'Koi Pond';
      case 'fountain':
        return 'Fountain';
      case 'bench':
        return 'Garden Bench';
      case 'lantern':
        return 'Lantern';
      default:
        return 'Decoration';
    }
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type,
        'slotIndex': slotIndex,
        'scale': scale,
      };

  factory GardenDecorationItem.fromJson(Map<String, dynamic> json) =>
      GardenDecorationItem(
        id: json['id'] as String,
        type: json['type'] as String,
        slotIndex: (json['slotIndex'] as int?) ?? 0,
        scale: ((json['scale'] as num?) ?? 1.0).toDouble(),
      );
}

@HiveType(typeId: 11)
class GardenSpaceModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  String style; // Forest, Japanese Zen, Tropical, Minimal Modern, Dark Luxury, Fantasy, Seasonal

  @HiveField(3)
  String lightingMode; // 'day', 'sunset', 'night', 'auto'

  @HiveField(4)
  String season; // 'spring', 'summer', 'autumn', 'winter'

  @HiveField(5)
  String layoutType; // 'grid_4x5', 'courtyard', 'terrace'

  @HiveField(6)
  List<GardenDecorationItem> decorations;

  @HiveField(7)
  bool petalsEnabled;

  @HiveField(8)
  bool firefliesEnabled;

  GardenSpaceModel({
    required this.id,
    required this.name,
    this.style = 'Forest',
    this.lightingMode = 'auto',
    this.season = 'spring',
    this.layoutType = 'grid_4x5',
    List<GardenDecorationItem>? decorations,
    this.petalsEnabled = true,
    this.firefliesEnabled = true,
  }) : decorations = decorations ?? [];

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'style': style,
        'lightingMode': lightingMode,
        'season': season,
        'layoutType': layoutType,
        'decorations': decorations.map((d) => d.toJson()).toList(),
        'petalsEnabled': petalsEnabled,
        'firefliesEnabled': firefliesEnabled,
      };

  factory GardenSpaceModel.fromJson(Map<String, dynamic> json) =>
      GardenSpaceModel(
        id: json['id'] as String,
        name: (json['name'] as String?) ?? 'Sanctuary',
        style: (json['style'] as String?) ?? 'Forest',
        lightingMode: (json['lightingMode'] as String?) ?? 'auto',
        season: (json['season'] as String?) ?? 'spring',
        layoutType: (json['layoutType'] as String?) ?? 'grid_4x5',
        decorations: ((json['decorations'] as List?) ?? [])
            .map((e) => GardenDecorationItem.fromJson(
                Map<String, dynamic>.from(e as Map)))
            .toList(),
        petalsEnabled: (json['petalsEnabled'] as bool?) ?? true,
        firefliesEnabled: (json['firefliesEnabled'] as bool?) ?? true,
      );
}
