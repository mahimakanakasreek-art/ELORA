// GENERATED CODE - HAND-MAINTAINED HIVE ADAPTER
part of 'challenge_model.dart';

class ChallengeModelAdapter extends TypeAdapter<ChallengeModel> {
  @override
  final int typeId = 3;

  @override
  ChallengeModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ChallengeModel(
      id: fields[0] as String,
      name: fields[1] as String,
      description: (fields[2] as String?) ?? '',
      category: (fields[3] as String?) ?? 'Self-improvement',
      startDate: fields[4] as DateTime,
      endDate: fields[5] as DateTime,
      dailyTarget: (fields[6] as double?) ?? 1.0,
      frequency: (fields[7] as String?) ?? 'daily',
      notes: (fields[8] as String?) ?? '',
      completionHistory: (fields[9] as Map?)?.cast<String, bool>(),
      isActive: (fields[10] as bool?) ?? true,
      isPaused: (fields[11] as bool?) ?? false,
      emoji: (fields[12] as String?) ?? '🎯',
      colorHex: (fields[13] as String?) ?? '1B4332',
      createdAt: fields[14] as DateTime?,
      unit: (fields[15] as String?) ?? 'day',
      isMarkedCompleted: (fields[16] as bool?) ?? false,
    );
  }

  @override
  void write(BinaryWriter writer, ChallengeModel obj) {
    writer
      ..writeByte(17)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.description)
      ..writeByte(3)
      ..write(obj.category)
      ..writeByte(4)
      ..write(obj.startDate)
      ..writeByte(5)
      ..write(obj.endDate)
      ..writeByte(6)
      ..write(obj.dailyTarget)
      ..writeByte(7)
      ..write(obj.frequency)
      ..writeByte(8)
      ..write(obj.notes)
      ..writeByte(9)
      ..write(obj.completionHistory)
      ..writeByte(10)
      ..write(obj.isActive)
      ..writeByte(11)
      ..write(obj.isPaused)
      ..writeByte(12)
      ..write(obj.emoji)
      ..writeByte(13)
      ..write(obj.colorHex)
      ..writeByte(14)
      ..write(obj.createdAt)
      ..writeByte(15)
      ..write(obj.unit)
      ..writeByte(16)
      ..write(obj.isMarkedCompleted);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ChallengeModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
