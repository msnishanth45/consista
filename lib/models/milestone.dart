import 'package:hive/hive.dart';

part 'milestone.g.dart';

@HiveType(typeId: 5)
class Milestone extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String habitId;

  @HiveField(2)
  int streakThreshold;

  @HiveField(3)
  String title;

  @HiveField(4)
  DateTime achievedAt;

  Milestone({
    required this.id,
    required this.habitId,
    required this.streakThreshold,
    required this.title,
    required this.achievedAt,
  });
}
