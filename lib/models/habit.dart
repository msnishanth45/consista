import 'package:hive/hive.dart';

part 'habit.g.dart';

@HiveType(typeId: 0)
enum HabitFrequency {
  @HiveField(0) daily,
  @HiveField(1) weekly,
  @HiveField(2) monthly,
}

@HiveType(typeId: 1)
enum HabitDifficulty {
  @HiveField(0) easy,
  @HiveField(1) medium,
  @HiveField(2) hard,
}

@HiveType(typeId: 4)
enum HabitCategory {
  @HiveField(0) fitness,
  @HiveField(1) learning,
  @HiveField(2) health,
  @HiveField(3) work,
  @HiveField(4) custom,
}

@HiveType(typeId: 2)
class Habit extends HiveObject {
  @HiveField(0) String id;
  @HiveField(1) String name;
  @HiveField(2) HabitFrequency frequency;
  @HiveField(3) HabitDifficulty difficulty;
  @HiveField(4) DateTime? reminderTime;
  @HiveField(5) DateTime createdAt;
  @HiveField(6) int currentStreak;
  @HiveField(7) int bestStreak;
  @HiveField(8) bool isArchived;
  @HiveField(9) DateTime? lastCompletedAt;
  @HiveField(10) bool isFreezeUsed;

  // -- New Advanced Fields --
  @HiveField(11) HabitCategory category;
  @HiveField(12) int weeklyTarget; 
  @HiveField(13) int colorValue; 
  @HiveField(14) int iconCodePoint; 
  @HiveField(15) int freezesUsedThisWeek;
  @HiveField(16) DateTime? lastFreezeResetAt;

  Habit({
    required this.id,
    required this.name,
    this.frequency = HabitFrequency.daily,
    this.difficulty = HabitDifficulty.easy,
    this.reminderTime,
    required this.createdAt,
    this.currentStreak = 0,
    this.bestStreak = 0,
    this.isArchived = false,
    this.lastCompletedAt,
    this.isFreezeUsed = false,
    this.category = HabitCategory.custom,
    this.weeklyTarget = 7,  // Default to daily everyday
    this.colorValue = 0xFF0D47A1, // Deep blue
    this.iconCodePoint = 0xe5fc, // Star icon
    this.freezesUsedThisWeek = 0,
    this.lastFreezeResetAt,
  });
}
