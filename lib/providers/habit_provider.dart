import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/habit.dart';
import '../services/habit_repository.dart';
import 'package:uuid/uuid.dart';

final habitRepositoryProvider = Provider((ref) => HabitRepository());

final habitListProvider = StateNotifierProvider<HabitListNotifier, List<Habit>>((ref) {
  final repository = ref.watch(habitRepositoryProvider);
  return HabitListNotifier(repository);
});

class HabitListNotifier extends StateNotifier<List<Habit>> {
  final HabitRepository _repository;

  HabitListNotifier(this._repository) : super([]) {
    _loadHabits();
  }

  void _loadHabits() {
    state = _repository.getAllHabits();
  }

  Future<void> addHabit({
    required String name,
    required HabitFrequency frequency,
    required HabitDifficulty difficulty,
    required HabitCategory category,
    required int weeklyTarget,
    required int colorValue,
    required int iconCodePoint,
    DateTime? reminderTime,
  }) async {
    final habit = Habit(
      id: const Uuid().v4(),
      name: name,
      frequency: frequency,
      difficulty: difficulty,
      category: category,
      weeklyTarget: weeklyTarget,
      colorValue: colorValue,
      iconCodePoint: iconCodePoint,
      reminderTime: reminderTime,
      createdAt: DateTime.now(),
    );
    await _repository.addHabit(habit);
    _loadHabits();
  }

  Future<void> completeHabit(String habitId, DateTime date) async {
    await _repository.completeHabit(habitId, date);
    final habit = _repository.getAllHabits().firstWhere((h) => h.id == habitId);
    habit.lastCompletedAt = date;
    await _repository.updateHabit(habit);
    _loadHabits();
  }

  Future<void> skipHabit(String habitId) async {
    final habit = _repository.getAllHabits().firstWhere((h) => h.id == habitId);
    habit.isFreezeUsed = true;
    habit.freezesUsedThisWeek++;
    await _repository.updateHabit(habit);
    _loadHabits();
  }

  Future<void> deleteHabit(String habitId) async {
    await _repository.deleteHabit(habitId);
    _loadHabits();
  }
}

// ============================
// Advanced Analytics Providers
// ============================

/// Calculates weighted score based on difficulty
final consistencyScoreProvider = Provider<double>((ref) {
  final habits = ref.watch(habitListProvider);
  if (habits.isEmpty) return 0.0;
  
  double totalPossibleScore = 0;
  double earnedScore = 0;

  for (var habit in habits) {
    int weight = _getDifficultyWeight(habit.difficulty);
    totalPossibleScore += weight;

    // Is completed today?
    if (habit.lastCompletedAt != null && 
        habit.lastCompletedAt!.day == DateTime.now().day &&
        habit.lastCompletedAt!.month == DateTime.now().month) {
      earnedScore += weight;
    }
  }
  
  return totalPossibleScore == 0 ? 0.0 : (earnedScore / totalPossibleScore) * 100;
});

int _getDifficultyWeight(HabitDifficulty diff) {
  switch (diff) {
    case HabitDifficulty.easy: return 1;
    case HabitDifficulty.medium: return 2;
    case HabitDifficulty.hard: return 3;
  }
}

/// Determines User Level based on overall score
final consistencyLevelProvider = Provider<String>((ref) {
  final score = ref.watch(consistencyScoreProvider);
  if (score < 25) return 'Beginner';
  if (score < 50) return 'Intermediate';
  if (score < 80) return 'Advanced';
  return 'Master';
});

/// Exposes the analytics patterns for Insights Screen
final missedPatternsProvider = Provider<Map<int, int>>((ref) {
  final repository = ref.watch(habitRepositoryProvider);
  return repository.analyzeMissedPatterns();
});
