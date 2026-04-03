# Consistency: Technical Documentation
**Version 1.0.0**
*By SM Developers*

---

## 1. Project Overview
Consistency is a modern habit-tracking application built with Flutter. It prioritizes offline-first data persistence, motivating streak-based rewards, and a premium aesthetic.

## 2. Core Architecture

### Persistence Layer (Hive)
The app uses **Hive** for local NoSQL storage. Initialization is managed by `HiveService`, which uses an idempotent setup to prevent duplicate adapter registration and box reopening.

#### TypeID Mapping (Critical)
*Required to prevent `HiveError: There is already a TypeAdapter for typeId X`.*

| TypeID | Entity | Description |
| --- | --- | --- |
| 0 | `HabitFrequency` | Enum for Daily, Weekly, Monthly. |
| 1 | `HabitDifficulty` | Enum for Easy, Medium, Hard. |
| 2 | `Habit` | The main habit configuration object. |
| 3 | `HabitEntry` | Records of daily completions. |
| 4 | `HabitCategory` | Enum for Fitness, Work, Health, etc. |
| 5 | `Milestone` | Achievement notifications for streaks. |

### State Management (Riverpod)
We use a top-down state management approach with **Riverpod**:
- `habitListProvider`: Manages the global list of habits.
- `habitRepositoryProvider`: Provides access to the Hive storage layer.
- `themeProvider`: Manages app-wide light/dark mode persistence.

## 3. Deployment & Build

### Android Build
Ensure `android/app/build.gradle` is configured with a valid `applicationId`. For production:
```bash
flutter build apk --split-per-abi
```

### Dependency Management
- **`path_provider`**: Used for locating the local storage directory.
- **`shared_preferences`**: Stores lightweight flags like "First Launch" and "Last Weekly Summary".

## 4. Key Workflows

### Habit Completion
1. User taps the completion button.
2. Haptic feedback is triggered.
3. `HabitListNotifier.completeHabit` is called.
4. Streak is updated, and a `HabitEntry` is recorded in Hive.
5. If a milestone (7, 14, 21...) is reached, a `MilestonePopup` is shown.

### Data Backup & Restore
- **Backup**: Serializes all habits and entries to a JSON file.
- **Restore**: Clears existing boxes and re-populates them from the imported JSON structure.

## 5. Maintenance Guide

### Creating New Models
1. Define the class in `lib/models/`.
2. Assign a unique **TypeID** (must be 6 or higher).
3. Annotate fields with `@HiveField`.
4. Run `flutter pub run build_runner build`.
5. Register the new adapter in `HiveService.init()`.

---
© 2026 SM Developers
*"Building Discipline, One Day at a Time."*
