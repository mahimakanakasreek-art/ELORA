// GENERATED CODE - HAND-MAINTAINED HIVE ADAPTER
part of 'garden_space_model.dart';

class GardenSpaceModelAdapter extends TypeAdapter<GardenSpaceModel> {
  @override
  final int typeId = 11;

  @override
  GardenSpaceModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return GardenSpaceModel(
      id: fields[0] as String,
      name: (fields[1] as String?) ?? 'Sanctuary',
      style: (fields[2] as String?) ?? 'Forest',
      lightingMode: (fields[3] as String?) ?? 'auto',
      season: (fields[4] as String?) ?? 'spring',
      layoutType: (fields[5] as String?) ?? 'grid_4x5',
      decorations: (fields[6] as List?)?.cast<GardenDecorationItem>(),
      petalsEnabled: (fields[7] as bool?) ?? true,
      firefliesEnabled: (fields[8] as bool?) ?? true,
    );
  }

  @override
  void write(BinaryWriter writer, GardenSpaceModel obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.style)
      ..writeByte(3)
      ..write(obj.lightingMode)
      ..writeByte(4)
      ..write(obj.season)
      ..writeByte(5)
      ..write(obj.layoutType)
      ..writeByte(6)
      ..write(obj.decorations)
      ..writeByte(7)
      ..write(obj.petalsEnabled)
      ..writeByte(8)
      ..write(obj.firefliesEnabled);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GardenSpaceModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class GardenDecorationItemAdapter extends TypeAdapter<GardenDecorationItem> {
  @override
  final int typeId = 12;

  @override
  GardenDecorationItem read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return GardenDecorationItem(
      id: fields[0] as String,
      type: fields[1] as String,
      slotIndex: (fields[2] as int?) ?? 0,
      scale: (fields[3] as double?) ?? 1.0,
    );
  }

  @override
  void write(BinaryWriter writer, GardenDecorationItem obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.type)
      ..writeByte(2)
      ..write(obj.slotIndex)
      ..writeByte(3)
      ..write(obj.scale);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GardenDecorationItemAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
