import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:csv/csv.dart';
import '../models/habit.dart';
import '../models/habit_entry.dart';
import 'hive_service.dart';


class BackupService {
  static Future<String?> backupData() async {
    try {
      final habits = HiveService.habitBox.values.toList();
      final entries = HiveService.habitEntryBox.values.toList();
      final milestones = HiveService.milestoneBox.values.toList();

      final data = {
        'habits': habits.map((h) => {
           // Basic info
          'id': h.id, 'name': h.name, 'frequency': h.frequency.index, 'difficulty': h.difficulty.index,
          'createdAt': h.createdAt.toIso8601String(), 'currentStreak': h.currentStreak,
          'bestStreak': h.bestStreak, 'isArchived': h.isArchived,
          'lastCompletedAt': h.lastCompletedAt?.toIso8601String(),
          // Advanced metrics
           'category': h.category.index, 'weeklyTarget': h.weeklyTarget, 
           'colorValue': h.colorValue, 'iconCodePoint': h.iconCodePoint,
           'freezesUsedThisWeek': h.freezesUsedThisWeek, 'isFreezeUsed': h.isFreezeUsed,
           'lastFreezeResetAt': h.lastFreezeResetAt?.toIso8601String(),
        }).toList(),
        'entries': entries.map((e) => {
          'id': e.id, 'habitId': e.habitId, 'date': e.date.toIso8601String(),
          'isCompleted': e.isCompleted, 'note': e.note,
        }).toList(),
        'milestones': milestones.map((m) => {
          'id': m.id, 'habitId': m.habitId, 'streakThreshold': m.streakThreshold,
          'title': m.title, 'achievedAt': m.achievedAt.toIso8601String(),
        }).toList(),
      };

      final jsonString = jsonEncode(data);
      
      Directory? directory;
      if (Platform.isAndroid) {
        directory = Directory('/storage/emulated/0/Download');
        if (!await directory.exists()) directory = await getExternalStorageDirectory();
      } else {
        directory = await getApplicationDocumentsDirectory();
      }

      final file = File('${directory!.path}/consistency_backup_${DateTime.now().millisecondsSinceEpoch}.json');
      await file.writeAsString(jsonString);

      // Track last backup
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('last_backup_date', DateTime.now().toIso8601String());

      return file.path;
    } catch (e) {
      return null;
    }
  }

  static Future<String?> exportToCSV() async {
    try {
      final habits = HiveService.habitBox.values.toList();
      List<List<dynamic>> rows = [];
      
      // Header
      rows.add(["Habit Name", "Category", "Created At", "Target (Days/Week)", "Current Streak", "Best Streak"]);

      for (var h in habits) {
        rows.add([
          h.name,
          h.category.toString().split('.').last.toUpperCase(),
          h.createdAt.toIso8601String().split('T').first,
          h.weeklyTarget,
          h.currentStreak,
          h.bestStreak,
        ]);
      }

      String csv = const ListToCsvConverter().convert(rows);

      Directory? directory;
      if (Platform.isAndroid) {
        directory = Directory('/storage/emulated/0/Download');
        if (!await directory.exists()) directory = await getExternalStorageDirectory();
      } else {
        directory = await getApplicationDocumentsDirectory();
      }

      final file = File('${directory!.path}/consistency_summary_${DateTime.now().millisecondsSinceEpoch}.csv');
      await file.writeAsString(csv);
      return file.path;
    } catch (e) {
      return null;
    }
  }

  static Future<bool> restoreData() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['json']);

      if (result != null) {
        File file = File(result.files.single.path!);
        String content = await file.readAsString();
        Map<String, dynamic> data = jsonDecode(content);

        await HiveService.habitBox.clear();
        await HiveService.habitEntryBox.clear();
        await HiveService.milestoneBox.clear();

        // Safe mapped restores
        final habitsData = data['habits'] as List;
        for (var h in habitsData) {
          final habit = Habit(
            id: h['id'], name: h['name'],
            frequency: HabitFrequency.values[h['frequency']],
            difficulty: HabitDifficulty.values[h['difficulty']],
            createdAt: DateTime.parse(h['createdAt']),
            currentStreak: h['currentStreak'], bestStreak: h['bestStreak'],
            isArchived: h['isArchived'],
            lastCompletedAt: h['lastCompletedAt'] != null ? DateTime.parse(h['lastCompletedAt']) : null,
            category: h['category'] != null ? HabitCategory.values[h['category']] : HabitCategory.custom,
            weeklyTarget: h['weeklyTarget'] ?? 7,
            colorValue: h['colorValue'] ?? 0xFF0D47A1,
            iconCodePoint: h['iconCodePoint'] ?? 0xe5fc,
            freezesUsedThisWeek: h['freezesUsedThisWeek'] ?? 0,
            isFreezeUsed: h['isFreezeUsed'] ?? false,
            lastFreezeResetAt: h['lastFreezeResetAt'] != null ? DateTime.parse(h['lastFreezeResetAt']) : null,
          );
          await HiveService.habitBox.put(habit.id, habit);
        }

        final entriesData = data['entries'] as List;
        for (var e in entriesData) {
          final entry = HabitEntry(
            id: e['id'], habitId: e['habitId'],
            date: DateTime.parse(e['date']), isCompleted: e['isCompleted'], note: e['note'],
          );
          await HiveService.habitEntryBox.put(entry.id, entry);
        }
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }
}
