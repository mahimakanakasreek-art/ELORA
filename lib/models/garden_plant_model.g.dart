// GENERATED CODE - HAND-MAINTAINED HIVE ADAPTER
part of 'garden_plant_model.dart';

class PlantTypeAdapter extends TypeAdapter<PlantType> {
  @override
  final int typeId = 7;

  @override
  PlantType read(BinaryReader reader) {
    final idx = reader.readByte();
    if (idx >= 0 && idx < PlantType.values.length) {
      return PlantType.values[idx];
    }
    return PlantType.rose;
  }

  @override
  void write(BinaryWriter writer, PlantType obj) {
    writer.writeByte(obj.index);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PlantTypeAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class GrowthStageAdapter extends TypeAdapter<GrowthStage> {
  @override
  final int typeId = 8;

  @override
  GrowthStage read(BinaryReader reader) {
    final idx = reader.readByte();
    if (idx >= 0 && idx < GrowthStage.values.length) {
      return GrowthStage.values[idx];
    }
    return GrowthStage.seed;
  }

  @override
  void write(BinaryWriter writer, GrowthStage obj) {
    writer.writeByte(obj.index);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GrowthStageAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class GardenPlantModelAdapter extends TypeAdapter<GardenPlantModel> {
  @override
  final int typeId = 9;

  @override
  GardenPlantModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return GardenPlantModel(
      id: fields[0] as String,
      type: (fields[1] as PlantType?) ?? PlantType.rose,
      growthStage: (fields[2] as GrowthStage?) ?? GrowthStage.seed,
      growthProgress: (fields[3] as int?) ?? 0,
      slotIndex: (fields[4] as int?) ?? 0,
      plantedAt: fields[5] as DateTime?,
      colorVariant: (fields[6] as String?) ?? 'natural',
      isRare: (fields[7] as bool?) ?? false,
      unlockedBy: fields[8] as String?,
      spaceId: (fields[9] as String?) ?? 'main_garden',
      scale: (fields[10] as double?) ?? 1.0,
    );
  }

  @override
  void write(BinaryWriter writer, GardenPlantModel obj) {
    writer
      ..writeByte(11)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.type)
      ..writeByte(2)
      ..write(obj.growthStage)
      ..writeByte(3)
      ..write(obj.growthProgress)
      ..writeByte(4)
      ..write(obj.slotIndex)
      ..writeByte(5)
      ..write(obj.plantedAt)
      ..writeByte(6)
      ..write(obj.colorVariant)
      ..writeByte(7)
      ..write(obj.isRare)
      ..writeByte(8)
      ..write(obj.unlockedBy)
      ..writeByte(9)
      ..write(obj.spaceId)
      ..writeByte(10)
      ..write(obj.scale);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GardenPlantModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
