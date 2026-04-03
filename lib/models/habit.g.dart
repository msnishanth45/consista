// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'habit.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class HabitAdapter extends TypeAdapter<Habit> {
  @override
  final int typeId = 2;

  @override
  Habit read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Habit(
      id: fields[0] as String,
      name: fields[1] as String,
      frequency: fields[2] as HabitFrequency,
      difficulty: fields[3] as HabitDifficulty,
      reminderTime: fields[4] as DateTime?,
      createdAt: fields[5] as DateTime,
      currentStreak: fields[6] as int,
      bestStreak: fields[7] as int,
      isArchived: fields[8] as bool,
      lastCompletedAt: fields[9] as DateTime?,
      isFreezeUsed: fields[10] as bool,
      category: fields[11] as HabitCategory,
      weeklyTarget: fields[12] as int,
      colorValue: fields[13] as int,
      iconCodePoint: fields[14] as int,
      freezesUsedThisWeek: fields[15] as int,
      lastFreezeResetAt: fields[16] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, Habit obj) {
    writer
      ..writeByte(17)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.frequency)
      ..writeByte(3)
      ..write(obj.difficulty)
      ..writeByte(4)
      ..write(obj.reminderTime)
      ..writeByte(5)
      ..write(obj.createdAt)
      ..writeByte(6)
      ..write(obj.currentStreak)
      ..writeByte(7)
      ..write(obj.bestStreak)
      ..writeByte(8)
      ..write(obj.isArchived)
      ..writeByte(9)
      ..write(obj.lastCompletedAt)
      ..writeByte(10)
      ..write(obj.isFreezeUsed)
      ..writeByte(11)
      ..write(obj.category)
      ..writeByte(12)
      ..write(obj.weeklyTarget)
      ..writeByte(13)
      ..write(obj.colorValue)
      ..writeByte(14)
      ..write(obj.iconCodePoint)
      ..writeByte(15)
      ..write(obj.freezesUsedThisWeek)
      ..writeByte(16)
      ..write(obj.lastFreezeResetAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is HabitAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class HabitFrequencyAdapter extends TypeAdapter<HabitFrequency> {
  @override
  final int typeId = 0;

  @override
  HabitFrequency read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return HabitFrequency.daily;
      case 1:
        return HabitFrequency.weekly;
      case 2:
        return HabitFrequency.monthly;
      default:
        return HabitFrequency.daily;
    }
  }

  @override
  void write(BinaryWriter writer, HabitFrequency obj) {
    switch (obj) {
      case HabitFrequency.daily:
        writer.writeByte(0);
        break;
      case HabitFrequency.weekly:
        writer.writeByte(1);
        break;
      case HabitFrequency.monthly:
        writer.writeByte(2);
        break;
    }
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

class HabitDifficultyAdapter extends TypeAdapter<HabitDifficulty> {
  @override
  final int typeId = 1;

  @override
  HabitDifficulty read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return HabitDifficulty.easy;
      case 1:
        return HabitDifficulty.medium;
      case 2:
        return HabitDifficulty.hard;
      default:
        return HabitDifficulty.easy;
    }
  }

  @override
  void write(BinaryWriter writer, HabitDifficulty obj) {
    switch (obj) {
      case HabitDifficulty.easy:
        writer.writeByte(0);
        break;
      case HabitDifficulty.medium:
        writer.writeByte(1);
        break;
      case HabitDifficulty.hard:
        writer.writeByte(2);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is HabitDifficultyAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class HabitCategoryAdapter extends TypeAdapter<HabitCategory> {
  @override
  final int typeId = 4;

  @override
  HabitCategory read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return HabitCategory.fitness;
      case 1:
        return HabitCategory.learning;
      case 2:
        return HabitCategory.health;
      case 3:
        return HabitCategory.work;
      case 4:
        return HabitCategory.custom;
      default:
        return HabitCategory.fitness;
    }
  }

  @override
  void write(BinaryWriter writer, HabitCategory obj) {
    switch (obj) {
      case HabitCategory.fitness:
        writer.writeByte(0);
        break;
      case HabitCategory.learning:
        writer.writeByte(1);
        break;
      case HabitCategory.health:
        writer.writeByte(2);
        break;
      case HabitCategory.work:
        writer.writeByte(3);
        break;
      case HabitCategory.custom:
        writer.writeByte(4);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is HabitCategoryAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
