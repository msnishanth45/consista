import 'package:flutter/foundation.dart' show debugPrint;
import 'package:hive_flutter/hive_flutter.dart';
import '../models/habit.dart';
import '../models/habit_entry.dart';
import '../models/milestone.dart';

/// Centralized Hive initialization service.
///
/// - Idempotent: safe to call multiple times (e.g. hot reload).
/// - All adapter registrations are guarded with [Hive.isAdapterRegistered].
/// - All box openings are guarded to skip already-open boxes.
/// - Errors are caught and re-thrown so [main.dart] can surface them.
class HiveService {
  // ── Prevents duplicate initialization across the app lifecycle ──────────────
  static bool _initialized = false;

  // ── Versioned box names – bump suffix on breaking schema changes ─────────────
  static const String habitBoxName = 'habits_v2';
  static const String habitEntryBoxName = 'habit_entries_v2';
  static const String milestoneBoxName = 'milestones_v2';
  static const String settingsBoxName = 'settings_v2';

  /// Initialises Hive exactly once. Subsequent calls are no-ops.
  ///
  /// Must be awaited in [main()] before [runApp] is called.
  /// Do NOT call this from providers, repositories, or UI layers.
  static Future<void> init() async {
    // ── Guard: skip if already initialised (hot reload safe) ─────────────────
    if (_initialized) {
      debugPrint('[HiveService] Already initialised – skipping.');
      return;
    }

    try {
      await Hive.initFlutter();

      // ── Adapter registration (typeId assignments match generated .g.dart files) ─
      //    typeId 0 → HabitFrequency
      //    typeId 1 → HabitDifficulty
      //    typeId 2 → Habit
      //    typeId 3 → HabitEntry
      //    typeId 4 → HabitCategory
      //    typeId 5 → Milestone
      // typeIds MUST match the values in the generated .g.dart files exactly.
      _registerAdapter(0, HabitFrequencyAdapter());   // typeId 0
      _registerAdapter(1, HabitDifficultyAdapter());  // typeId 1
      _registerAdapter(2, HabitAdapter());            // typeId 2
      _registerAdapter(3, HabitEntryAdapter());       // typeId 3
      _registerAdapter(4, HabitCategoryAdapter());    // typeId 4
      _registerAdapter(5, MilestoneAdapter());        // typeId 5

      // ── Box opening (skipped if the box is already open) ─────────────────────
      await _openBox<Habit>(habitBoxName);
      await _openBox<HabitEntry>(habitEntryBoxName);
      await _openBox<Milestone>(milestoneBoxName);
      await _openBox(settingsBoxName);

      _initialized = true;
      debugPrint('[HiveService] Initialisation complete.');
    } catch (e, stackTrace) {
      debugPrint('[HiveService] Initialisation failed: $e');
      debugPrint('[HiveService] Stack trace: $stackTrace');
      // Re-throw so main.dart can display the InitializationErrorApp.
      rethrow;
    }
  }

  // ── Typed box accessors ───────────────────────────────────────────────────────
  static Box<Habit> get habitBox => Hive.box<Habit>(habitBoxName);
  static Box<HabitEntry> get habitEntryBox =>
      Hive.box<HabitEntry>(habitEntryBoxName);
  static Box<Milestone> get milestoneBox => Hive.box<Milestone>(milestoneBoxName);
  static Box get settingsBox => Hive.box(settingsBoxName);

  // ── Private helpers ───────────────────────────────────────────────────────────

  /// Registers [adapter] only if its [typeId] has not been registered yet.
  static void _registerAdapter<T>(int typeId, TypeAdapter<T> adapter) {
    if (!Hive.isAdapterRegistered(typeId)) {
      Hive.registerAdapter(adapter);
      debugPrint('[HiveService] Registered adapter typeId=$typeId');
    } else {
      debugPrint('[HiveService] Adapter typeId=$typeId already registered – skipping.');
    }
  }

  /// Opens a typed box only if it is not already open.
  static Future<void> _openBox<T>(String name) async {
    if (Hive.isBoxOpen(name)) {
      debugPrint('[HiveService] Box "$name" already open – skipping.');
      return;
    }
    await Hive.openBox<T>(name);
    debugPrint('[HiveService] Opened box "$name".');
  }
}
