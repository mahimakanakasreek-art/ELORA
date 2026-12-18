// GENERATED CODE - HAND-MAINTAINED HIVE ADAPTER
part of 'tracker_model.dart';

class TrackerTypeAdapter extends TypeAdapter<TrackerType> {
  @override
  final int typeId = 5;

  @override
  TrackerType read(BinaryReader reader) {
    final idx = reader.readByte();
    if (idx >= 0 && idx < TrackerType.values.length) {
      return TrackerType.values[idx];
    }
    return TrackerType.yesNo;
  }

  @override
  void write(BinaryWriter writer, TrackerType obj) {
    writer.writeByte(obj.index);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TrackerTypeAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class TrackerModelAdapter extends TypeAdapter<TrackerModel> {
  @override
  final int typeId = 6;

  @override
  TrackerModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return TrackerModel(
      id: fields[0] as String,
      name: fields[1] as String,
      type: (fields[2] as TrackerType?) ?? TrackerType.yesNo,
      emoji: (fields[3] as String?) ?? '📊',
      colorHex: (fields[4] as String?) ?? '2D6A4F',
      target: fields[5] as double?,
      unit: fields[6] as String?,
      frequency: (fields[7] as String?) ?? 'daily',
      reminderTime: fields[8] as String?,
      startDate: fields[9] as DateTime,
      endDate: fields[10] as DateTime?,
      history: (fields[11] as Map?)?.cast<String, String>(),
      linkedHabitIds: (fields[12] as List?)?.cast<String>(),
      linkedChallengeIds: (fields[13] as List?)?.cast<String>(),
      createdAt: fields[14] as DateTime?,
      isActive: (fields[15] as bool?) ?? true,
    );
  }

  @override
  void write(BinaryWriter writer, TrackerModel obj) {
    writer
      ..writeByte(16)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.type)
      ..writeByte(3)
      ..write(obj.emoji)
      ..writeByte(4)
      ..write(obj.colorHex)
      ..writeByte(5)
      ..write(obj.target)
      ..writeByte(6)
      ..write(obj.unit)
      ..writeByte(7)
      ..write(obj.frequency)
      ..writeByte(8)
      ..write(obj.reminderTime)
      ..writeByte(9)
      ..write(obj.startDate)
      ..writeByte(10)
      ..write(obj.endDate)
      ..writeByte(11)
      ..write(obj.history)
      ..writeByte(12)
      ..write(obj.linkedHabitIds)
      ..writeByte(13)
      ..write(obj.linkedChallengeIds)
      ..writeByte(14)
      ..write(obj.createdAt)
      ..writeByte(15)
      ..write(obj.isActive);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TrackerModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
