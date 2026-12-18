import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';
import '../models/garden_plant_model.dart';
import '../models/garden_space_model.dart';
import '../core/constants/app_constants.dart';

class GardenProvider extends ChangeNotifier {
  Box<GardenPlantModel>? _plantBox;
  Box<GardenSpaceModel>? _spaceBox;
  static const _uuid = Uuid();
  static const int maxSlots = 20;

  String _activeSpaceId = 'main_garden';

  GardenProvider() {
    _loadIfOpen();
  }

  void _loadIfOpen() {
    if (Hive.isBoxOpen(AppConstants.gardenBox)) {
      _plantBox = Hive.box<GardenPlantModel>(AppConstants.gardenBox);
    }
    if (Hive.isBoxOpen(AppConstants.gardenSpacesBox)) {
      _spaceBox = Hive.box<GardenSpaceModel>(AppConstants.gardenSpacesBox);
      _ensureDefaultSpace();
    }
  }

  Future<void> init() async {
    if (!Hive.isBoxOpen(AppConstants.gardenBox)) {
      _plantBox = await Hive.openBox<GardenPlantModel>(AppConstants.gardenBox);
    } else {
      _plantBox = Hive.box<GardenPlantModel>(AppConstants.gardenBox);
    }
    if (!Hive.isBoxOpen(AppConstants.gardenSpacesBox)) {
      _spaceBox =
          await Hive.openBox<GardenSpaceModel>(AppConstants.gardenSpacesBox);
    } else {
      _spaceBox = Hive.box<GardenSpaceModel>(AppConstants.gardenSpacesBox);
    }
    _ensureDefaultSpace();
    notifyListeners();
  }

  void _ensureDefaultSpace() {
    if (_spaceBox != null && _spaceBox!.isEmpty) {
      final main = GardenSpaceModel(
        id: 'main_garden',
        name: 'My Sanctuary',
        style: 'Forest',
      );
      _spaceBox!.put(main.id, main);
    }
    if (_spaceBox != null && _spaceBox!.isNotEmpty) {
      if (!_spaceBox!.containsKey(_activeSpaceId)) {
        _activeSpaceId = _spaceBox!.values.first.id;
      }
    }
  }

  List<GardenSpaceModel> get spaces => _spaceBox?.values.toList() ?? [];

  GardenSpaceModel get activeSpace {
    _ensureDefaultSpace();
    return _spaceBox?.get(_activeSpaceId) ??
        GardenSpaceModel(id: 'main_garden', name: 'My Sanctuary');
  }

  String get activeSpaceId => _activeSpaceId;

  List<GardenPlantModel> get allPlants => _plantBox?.values.toList() ?? [];

  List<GardenPlantModel> get plants =>
      allPlants.where((p) => p.spaceId == _activeSpaceId).toList();

  List<PlantType> get allPlantTypes => PlantType.values;

  bool isPlantTypeUnlocked(PlantType type, int userXp,
      {int challengesCompleted = 0}) {
    final req = GardenPlantModel.xpRequirementFor(type);
    if (userXp >= req) return true;
    if (type == PlantType.fantasyTree && challengesCompleted >= 3) return true;
    return false;
  }

  GardenPlantModel? plantAtSlot(int slot) {
    try {
      return plants.firstWhere((p) => p.slotIndex == slot);
    } catch (_) {
      return null;
    }
  }

  GardenDecorationItem? decorationAtSlot(int slot) {
    try {
      return activeSpace.decorations.firstWhere((d) => d.slotIndex == slot);
    } catch (_) {
      return null;
    }
  }

  bool isSlotOccupied(int slot) =>
      plantAtSlot(slot) != null || decorationAtSlot(slot) != null;

  void selectSpace(String spaceId) {
    if (_spaceBox?.containsKey(spaceId) ?? false) {
      _activeSpaceId = spaceId;
      notifyListeners();
    }
  }

  Future<GardenSpaceModel> createSpace({
    required String name,
    String style = 'Forest',
  }) async {
    final space = GardenSpaceModel(
      id: _uuid.v4(),
      name: name.trim().isEmpty ? 'New Garden' : name.trim(),
      style: style,
    );
    await _spaceBox?.put(space.id, space);
    _activeSpaceId = space.id;
    notifyListeners();
    return space;
  }

  Future<void> updateActiveSpace({
    String? name,
    String? style,
    String? lightingMode,
    String? season,
    String? layoutType,
    bool? petalsEnabled,
    bool? firefliesEnabled,
  }) async {
    final space = activeSpace;
    if (name != null) space.name = name;
    if (style != null) space.style = style;
    if (lightingMode != null) space.lightingMode = lightingMode;
    if (season != null) space.season = season;
    if (layoutType != null) space.layoutType = layoutType;
    if (petalsEnabled != null) space.petalsEnabled = petalsEnabled;
    if (firefliesEnabled != null) space.firefliesEnabled = firefliesEnabled;
    if (space.isInBox) await space.save();
    notifyListeners();
  }

  Future<GardenPlantModel?> addPlant(
    PlantType type,
    int slot, {
    String colorVariant = 'natural',
  }) async {
    if (isSlotOccupied(slot)) return null;
    final plant = GardenPlantModel(
      id: _uuid.v4(),
      type: type,
      slotIndex: slot,
      colorVariant: colorVariant,
      isRare: GardenPlantModel.xpRequirementFor(type) >= 2500,
      spaceId: _activeSpaceId,
    );
    await _plantBox?.put(plant.id, plant);
    notifyListeners();
    return plant;
  }

  Future<void> removePlant(String id) async {
    await _plantBox?.delete(id);
    notifyListeners();
  }

  Future<void> resizePlant(String id, double scale) async {
    final p = _plantBox?.get(id);
    if (p == null) return;
    p.scale = scale.clamp(0.7, 1.4);
    await p.save();
    notifyListeners();
  }

  Future<bool> movePlant(String id, int newSlot) async {
    if (newSlot < 0 || newSlot >= maxSlots) return false;
    if (isSlotOccupied(newSlot)) return false;
    final plant = _plantBox?.get(id);
    if (plant == null) return false;
    plant.slotIndex = newSlot;
    await plant.save();
    notifyListeners();
    return true;
  }

  Future<bool> addDecoration(String type, int slot) async {
    if (isSlotOccupied(slot)) return false;
    final space = activeSpace;
    space.decorations = [
      ...space.decorations,
      GardenDecorationItem(
        id: _uuid.v4(),
        type: type,
        slotIndex: slot,
      ),
    ];
    if (space.isInBox) await space.save();
    notifyListeners();
    return true;
  }

  Future<void> removeDecoration(String id) async {
    final space = activeSpace;
    space.decorations =
        space.decorations.where((d) => d.id != id).toList();
    if (space.isInBox) await space.save();
    notifyListeners();
  }

  Future<void> resizeDecoration(String id, double scale) async {
    final space = activeSpace;
    space.decorations = space.decorations.map((d) {
      if (d.id == id) {
        return GardenDecorationItem(
          id: d.id,
          type: d.type,
          slotIndex: d.slotIndex,
          scale: scale.clamp(0.7, 1.5),
        );
      }
      return d;
    }).toList();
    if (space.isInBox) await space.save();
    notifyListeners();
  }

  Future<bool> moveDecoration(String id, int newSlot) async {
    if (isSlotOccupied(newSlot)) return false;
    final space = activeSpace;
    space.decorations = space.decorations.map((d) {
      if (d.id == id) {
        return GardenDecorationItem(
          id: d.id,
          type: d.type,
          slotIndex: newSlot,
          scale: d.scale,
        );
      }
      return d;
    }).toList();
    if (space.isInBox) await space.save();
    notifyListeners();
    return true;
  }

  /// Called when habits or challenges are completed — grows plants (never regresses).
  Future<void> onHabitsCompleted(int completedCount) async {
    if (completedCount <= 0) return;
    for (final plant in allPlants) {
      plant.addGrowth(completedCount * 5);
    }
    notifyListeners();
  }

  Future<void> waterPlant(String id) async {
    final p = _plantBox?.get(id);
    if (p == null) return;
    p.addGrowth(10);
    notifyListeners();
  }

  int get fullyGrownCount =>
      allPlants.where((p) => p.growthStage == GrowthStage.fullyGrown).length;

  int get totalGrowthProgress {
    if (allPlants.isEmpty) return 0;
    return allPlants.map((p) => p.growthProgress).reduce((a, b) => a + b) ~/
        allPlants.length;
  }

  Future<void> replaceAllFromCloud({
    required List<GardenPlantModel> plants,
    required List<GardenSpaceModel> spaces,
  }) async {
    for (final s in spaces) {
      await _spaceBox?.put(s.id, s);
    }
    for (final p in plants) {
      await _plantBox?.put(p.id, p);
    }
    _ensureDefaultSpace();
    notifyListeners();
  }
}
