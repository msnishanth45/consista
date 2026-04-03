import 'package:hive/hive.dart';
import '../models/habit.dart';
import '../models/habit_entry.dart';
import 'hive_service.dart';

class HabitRepository {
  Box<Habit> get _habitBox => HiveService.habitBox;
  Box<HabitEntry> get _entryBox => HiveService.habitEntryBox;

  List<Habit> getAllHabits() {
    return _habitBox.values.where((h) => !h.isArchived).toList();
  }

  Future<void> addHabit(Habit habit) async {
    await _habitBox.put(habit.id, habit);
  }

  Future<void> updateHabit(Habit habit) async {
    await habit.save();
  }

  Future<void> deleteHabit(String id) async {
    await _habitBox.delete(id);
    // Also delete entries
    final entries = _entryBox.values.where((e) => e.habitId == id).toList();
    for (var entry in entries) {
      await entry.delete();
    }
  }

  List<HabitEntry> getEntriesForHabit(String habitId) {
    return _entryBox.values.where((e) => e.habitId == habitId).toList();
  }

  /// Calendar utility to get all entries for a specific month
  List<HabitEntry> getEntriesForMonth(DateTime month) {
    return _entryBox.values.where((e) {
      return e.date.year == month.year && e.date.month == month.month;
    }).toList();
  }

  /// Insights Engine: Analyzes missed days (e.g., weekends vs weekdays)
  Map<int, int> analyzeMissedPatterns() {
    // 1=Mon, ..., 7=Sun
    final missedDaysCounts = <int, int>{
      1: 0, 2: 0, 3: 0, 4: 0, 5: 0, 6: 0, 7: 0
    };

    final habits = getAllHabits();
    for (var habit in habits) {
      final entries = getEntriesForHabit(habit.id);
      if (entries.isEmpty) continue;
      
      final startDate = habit.createdAt;
      final endDate = DateTime.now();

      // Simple iteration over all days from creation to today
      for (var d = startDate; d.isBefore(endDate); d = d.add(const Duration(days: 1))) {
        final entry = entries.firstWhere(
           (e) => e.date.year == d.year && e.date.month == d.month && e.date.day == d.day,
           orElse: () => HabitEntry(id: '', habitId: '', date: d, isCompleted: false)
        );
        if (!entry.isCompleted) {
          missedDaysCounts[d.weekday] = (missedDaysCounts[d.weekday] ?? 0) + 1;
        }
      }
    }
    return missedDaysCounts;
  }

  Future<void> completeHabit(String habitId, DateTime date, {String? note}) async {
    final habit = _habitBox.get(habitId);
    if (habit == null) return;

    final entryId = '${habitId}_${date.year}${date.month}${date.day}';
    final entry = HabitEntry(
      id: entryId,
      habitId: habitId,
      date: date,
      isCompleted: true,
      note: note,
    );

    await _entryBox.put(entryId, entry);
    // Refresh freeze limit based on week
    _refreshWeeklyFreeze(habit);
    
    // Update streaks
    _updateStreaks(habit);
    await habit.save();
  }

  void _refreshWeeklyFreeze(Habit habit) {
    final now = DateTime.now();
    // Reset freeze if last reset was null or from a previous week.
    // Simplifying weekly delta calculation.
    if (habit.lastFreezeResetAt == null) {
      habit.freezesUsedThisWeek = 0;
      habit.lastFreezeResetAt = now;
      return;
    }

    final diff = now.difference(habit.lastFreezeResetAt!).inDays;
    // If it's been more than 7 days, or we've crossed into a new Monday
    if (diff >= 7 || habit.lastFreezeResetAt!.weekday > now.weekday) {
      habit.freezesUsedThisWeek = 0;
      habit.lastFreezeResetAt = now;
    }
  }

  void _updateStreaks(Habit habit) {
    final entries = getEntriesForHabit(habit.id)
        .where((e) => e.isCompleted)
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));

    // For simplicity, we implement a robust but lighter streak algorithm:
    // A streak continues if differences between tracked dates <= 2 IF a freeze was available.
    if (entries.isEmpty) {
      habit.currentStreak = 0;
      return;
    }

    int streak = 0;
    DateTime today = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
    DateTime lastEntryDate = DateTime(entries.first.date.year, entries.first.date.month, entries.first.date.day);

    final diff = today.difference(lastEntryDate).inDays;
    
    // Allows 1 freeze gap
    if (diff > 1 && diff <= 2 && habit.freezesUsedThisWeek < 1) {
        // Technically missed yesterday, but we have a freeze!
        habit.freezesUsedThisWeek++;
        habit.isFreezeUsed = true; // flag to show visually
    } else if (diff > 1) {
      habit.currentStreak = 0;
      return; // streak broken
    } else {
      habit.isFreezeUsed = false;
    }

    // Now count backward
    streak = 1;
    for (int i = 0; i < entries.length - 1; i++) {
      DateTime current = DateTime(entries[i].date.year, entries[i].date.month, entries[i].date.day);
      DateTime next = DateTime(entries[i+1].date.year, entries[i+1].date.month, entries[i+1].date.day);
      
      final gap = current.difference(next).inDays;
      if (gap == 1) {
        streak++;
      } else if (gap == 2 && habit.freezesUsedThisWeek < 1) { // 1 freeze
         streak++;
      } else {
        break; // streak ends
      }
    }
    habit.currentStreak = streak;

    if (habit.currentStreak > habit.bestStreak) {
      habit.bestStreak = habit.currentStreak;
    }
  }
}
