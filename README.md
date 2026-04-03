# Consistency 🚀
### Build Discipline. Every. Single. Day.
**by SM Developers**

---

Consistency is a premium, offline-first habit tracking application designed for reliability and elegance. It helps you stay focused on your daily goals with meaningful streaks, progress visualizations, and automated reminders.

![App Header](https://raw.githubusercontent.com/SM-Developers/Consistency/main/assets/banner.png) *(Placeholder)*

## ✨ Key Features

- **🏆 Dynamic Streaks**: Celebrate your progress with automated milestone popups at key intervals (7, 14, 21, 50, 100 days).
- **📊 Detailed Analytics**: Visual insights with progress rings and consistency scores to track your growth over time.
- **🛡️ Rock-Solid Sync**: Offline-first storage using Hive with a robust, idempotent initialization engine.
- **📥 Data Portability**: Export and import your data via JSON backups to ensure you never lose your progress.
- **🌓 Dark Mode Support**: A beautiful gradient-driven UI that feels premium in both light and dark environments.
- **🔔 Smart Notifications**: Local reminders to keep you on track throughout the day.

## 🛠️ Tech Stack

- **Framework**: [Flutter](https://flutter.dev)
- **State Management**: [Riverpod](https://riverpod.dev)
- **Database**: [Hive](https://docs.hivedb.dev) (NoSQL, high performance)
- **Charts**: [FL Chart](https://github.com/imaNNeo/fl_chart)
- **Theming**: Custom Premium Design System with [Outfit Google Fonts](https://fonts.google.com/specimen/Outfit)

## 🚀 Getting Started

### Prerequisites

- Flutter SDK (Latest Stable)
- Java 17+ (for Android builds)
- Android Studio / VS Code

### Installation

1. **Clone the repository**:
   ```bash
   git clone https://github.com/SM-Developers/Consistency.git
   cd Consistency
   ```

2. **Install dependencies**:
   ```bash
   flutter pub get
   ```

3. **Generate Hive Adapters**:
   ```bash
   flutter pub run build_runner build --delete-conflicting-outputs
   ```

4. **Run the app**:
   ```bash
   flutter run
   ```

## 📂 Architecture

- **`lib/models/`**: Strongly typed data models with Hive annotations.
- **`lib/services/`**: Centralized logic for storage (`HiveService`), database operations (`HabitRepository`), notifications, and backups.
- **`lib/providers/`**: Global state management driven by Riverpod.
- **`lib/ui/`**: 
  - `screens/`: Individual app pages.
  - `widgets/`: Reusable, atomic UI components like `ConsistencyScaffold`.

## 🏗️ Storage Schema (Hive TypeIds)

We use a strict TypeId mapping to prevent data corruption:
- `0`: HabitFrequency (Enum)
- `1`: HabitDifficulty (Enum)
- `2`: Habit (Class)
- `3`: HabitEntry (Class)
- `4`: HabitCategory (Enum)
- `5`: Milestone (Class)

## 📄 License

Designed and developed by **SM Developers**. All rights reserved.

---
*"Consistency is what transforms average into excellence."*
