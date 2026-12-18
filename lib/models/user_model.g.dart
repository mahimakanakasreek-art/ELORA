// GENERATED CODE - HAND-MAINTAINED HIVE ADAPTER
part of 'user_model.dart';

class UserModelAdapter extends TypeAdapter<UserModel> {
  @override
  final int typeId = 4;

  @override
  UserModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return UserModel(
      id: fields[0] as String,
      name: (fields[1] as String?) ?? 'Explorer',
      email: (fields[2] as String?) ?? '',
      avatarId: (fields[3] as String?) ?? 'avatar_1',
      xp: (fields[4] as int?) ?? 0,
      level: (fields[5] as int?) ?? 1,
      joinedAt: fields[6] as DateTime?,
      lastActiveAt: fields[7] as DateTime?,
      totalHabitsCreated: (fields[8] as int?) ?? 0,
      totalChallengesCompleted: (fields[9] as int?) ?? 0,
      longestStreak: (fields[10] as int?) ?? 0,
      totalGardenPlants: (fields[11] as int?) ?? 0,
      totalHabitsCompleted: (fields[12] as int?) ?? 0,
      profileBio: (fields[13] as String?) ?? 'Becoming better every day.',
      backgroundColorHex: (fields[14] as String?) ?? '1B4332',
      pinnedBadgeIds: (fields[15] as List?)?.cast<String>(),
      unlockedCollectibleIds: (fields[16] as List?)?.cast<String>(),
      avatarConfig: (fields[17] as Map?)?.cast<String, String>(),
      rankHistory: (fields[18] as List?)?.cast<String>(),
      isCloudAccount: (fields[19] as bool?) ?? false,
    );
  }

  @override
  void write(BinaryWriter writer, UserModel obj) {
    writer
      ..writeByte(20)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.email)
      ..writeByte(3)
      ..write(obj.avatarId)
      ..writeByte(4)
      ..write(obj.xp)
      ..writeByte(5)
      ..write(obj.level)
      ..writeByte(6)
      ..write(obj.joinedAt)
      ..writeByte(7)
      ..write(obj.lastActiveAt)
      ..writeByte(8)
      ..write(obj.totalHabitsCreated)
      ..writeByte(9)
      ..write(obj.totalChallengesCompleted)
      ..writeByte(10)
      ..write(obj.longestStreak)
      ..writeByte(11)
      ..write(obj.totalGardenPlants)
      ..writeByte(12)
      ..write(obj.totalHabitsCompleted)
      ..writeByte(13)
      ..write(obj.profileBio)
      ..writeByte(14)
      ..write(obj.backgroundColorHex)
      ..writeByte(15)
      ..write(obj.pinnedBadgeIds)
      ..writeByte(16)
      ..write(obj.unlockedCollectibleIds)
      ..writeByte(17)
      ..write(obj.avatarConfig)
      ..writeByte(18)
      ..write(obj.rankHistory)
      ..writeByte(19)
      ..write(obj.isCloudAccount);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
