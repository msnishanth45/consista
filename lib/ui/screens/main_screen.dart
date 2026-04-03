import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'home_screen.dart';
import 'calendar_screen.dart';
import 'insights_screen.dart';
import 'settings_screen.dart';
import '../widgets/consistency_scaffold.dart';
import 'add_habit_screen.dart';
import '../widgets/weekly_summary_popup.dart';
import '../../providers/habit_provider.dart';
import '../../services/notification_service.dart';

// State provider to track the active tab
final bottomNavIndexProvider = StateProvider<int>((ref) => 0);

class MainScreen extends ConsumerStatefulWidget {
  const MainScreen({super.key});

  @override
  ConsumerState<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends ConsumerState<MainScreen> {
  @override
  void initState() {
    super.initState();
    _handleBackgroundRetention();
    _checkWeeklySummary();
  }

  Future<void> _handleBackgroundRetention() async {
    // Reset the 48 hour comeback reminder every time app opens
    await NotificationService().updateComebackReminder();
  }

  Future<void> _checkWeeklySummary() async {
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.now();

    if (now.weekday == DateTime.sunday) {
      final lastShownKey = 'last_weekly_summary_${now.year}_${now.month}_${now.day}';
      final bool hasShownToday = prefs.getBool(lastShownKey) ?? false;

      if (!hasShownToday) {
        await prefs.setBool(lastShownKey, true);
        // Defer to next frame — context is used in a separate sync method, not here
        WidgetsBinding.instance.addPostFrameCallback((_) => _showWeeklySummaryDialog());
      }
    }
  }

  /// Called synchronously from addPostFrameCallback — safe to use context here.
  void _showWeeklySummaryDialog() {
    if (!mounted) return;
    final habits = ref.read(habitListProvider);
    if (habits.isEmpty) return;

    final score = ref.read(consistencyScoreProvider);
    final sortedHabits = [...habits]..sort((a, b) => b.currentStreak.compareTo(a.currentStreak));

    showDialog(
      context: context,
      builder: (_) => WeeklySummaryPopup(
        completionPercentage: score,
        bestHabitName: sortedHabits.first.name,
        highestStreak: '${sortedHabits.first.currentStreak} Days',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentIndex = ref.watch(bottomNavIndexProvider);

    final screens = const [
      HomeScreen(),
      CalendarScreen(),
      InsightsScreen(),
      SettingsScreen(),
    ];

    return ConsistencyScaffold(
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        transitionBuilder: (Widget child, Animation<double> animation) {
          return FadeTransition(opacity: animation, child: child);
        },
        child: screens[currentIndex],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Container(
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(30),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                )
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(30),
              child: BottomNavigationBar(
                currentIndex: currentIndex,
                onTap: (index) => ref.read(bottomNavIndexProvider.notifier).state = index,
                type: BottomNavigationBarType.fixed,
                showSelectedLabels: false,
                showUnselectedLabels: false,
                elevation: 0,
                backgroundColor: Colors.transparent,
                selectedItemColor: const Color(0xFF0D47A1),
                unselectedItemColor: Colors.grey,
                items: const [
                  BottomNavigationBarItem(icon: Icon(Icons.home_rounded), label: 'Home'),
                  BottomNavigationBarItem(icon: Icon(Icons.calendar_month_rounded), label: 'Calendar'),
                  BottomNavigationBarItem(icon: Icon(Icons.insights_rounded), label: 'Insights'),
                  BottomNavigationBarItem(icon: Icon(Icons.person_rounded), label: 'Settings'),
                ],
              ),
            ),
          ),
        ),
      ),
      floatingActionButton: currentIndex == 0
          ? FloatingActionButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AddHabitScreen()),
              ),
              backgroundColor: const Color(0xFFFF9800),
              elevation: 4,
              child: const Icon(Icons.add, color: Colors.white),
            )
          : null,
    );
  }
}
