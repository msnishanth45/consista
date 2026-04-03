import 'package:hive/hive.dart';

part 'habit_entry.g.dart';

@HiveType(typeId: 3)
class HabitEntry extends HiveObject {
  @HiveField(0) String id;
  @HiveField(1) String habitId;
  @HiveField(2) DateTime date;
  @HiveField(3) bool isCompleted;
  
  // -- New Advanced Fields --
  @HiveField(4) String? note;

  HabitEntry({
    required this.id,
    required this.habitId,
    required this.date,
    this.isCompleted = true,
    this.note,
  });
}
