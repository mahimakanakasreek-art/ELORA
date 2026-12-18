// GENERATED CODE - HAND-MAINTAINED HIVE ADAPTER
part of 'habit_model.dart';

class HabitModelAdapter extends TypeAdapter<HabitModel> {
  @override
  final int typeId = 0;

  @override
  HabitModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return HabitModel(
      id: fields[0] as String,
      name: fields[1] as String,
      emoji: (fields[2] as String?) ?? '🌱',
      colorHex: (fields[3] as String?) ?? '1B4332',
      type: (fields[4] as HabitType?) ?? HabitType.yesNo,
      target: (fields[5] as double?) ?? 1.0,
      unit: (fields[6] as String?) ?? 'times',
      frequency: (fields[7] as HabitFrequency?) ?? HabitFrequency.daily,
      selectedDays: (fields[8] as List?)?.cast<int>(),
      startDate: fields[9] as DateTime,
      endDate: fields[10] as DateTime?,
      reminderTime: fields[11] as String?,
      completionHistory: (fields[12] as Map?)?.cast<String, double>(),
      createdAt: fields[13] as DateTime?,
      isArchived: (fields[14] as bool?) ?? false,
      isPaused: (fields[15] as bool?) ?? false,
      description: fields[16] as String?,
      linkedChallengeIds: (fields[17] as List?)?.cast<String>(),
    );
  }

  @override
  void write(BinaryWriter writer, HabitModel obj) {
    writer
      ..writeByte(18)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.emoji)
      ..writeByte(3)
      ..write(obj.colorHex)
      ..writeByte(4)
      ..write(obj.type)
      ..writeByte(5)
      ..write(obj.target)
      ..writeByte(6)
      ..write(obj.unit)
      ..writeByte(7)
      ..write(obj.frequency)
      ..writeByte(8)
      ..write(obj.selectedDays)
      ..writeByte(9)
      ..write(obj.startDate)
      ..writeByte(10)
      ..write(obj.endDate)
      ..writeByte(11)
      ..write(obj.reminderTime)
      ..writeByte(12)
      ..write(obj.completionHistory)
      ..writeByte(13)
      ..write(obj.createdAt)
      ..writeByte(14)
      ..write(obj.isArchived)
      ..writeByte(15)
      ..write(obj.isPaused)
      ..writeByte(16)
      ..write(obj.description)
      ..writeByte(17)
      ..write(obj.linkedChallengeIds);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is HabitModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class HabitTypeAdapter extends TypeAdapter<HabitType> {
  @override
  final int typeId = 1;

  @override
  HabitType read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return HabitType.yesNo;
      case 1:
        return HabitType.numeric;
      case 2:
        return HabitType.timeBased;
      case 3:
        return HabitType.countBased;
      default:
        return HabitType.yesNo;
    }
  }

  @override
  void write(BinaryWriter writer, HabitType obj) {
    writer.writeByte(obj.index);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is HabitTypeAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class HabitFrequencyAdapter extends TypeAdapter<HabitFrequency> {
  @override
  final int typeId = 2;

  @override
  HabitFrequency read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return HabitFrequency.daily;
      case 1:
        return HabitFrequency.weekdays;
      case 2:
        return HabitFrequency.custom;
      default:
        return HabitFrequency.daily;
    }
  }

  @override
  void write(BinaryWriter writer, HabitFrequency obj) {
    writer.writeByte(obj.index);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is HabitFrequencyAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
