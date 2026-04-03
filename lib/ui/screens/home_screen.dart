import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../providers/habit_provider.dart';
import '../../providers/theme_provider.dart';
import '../../services/quote_service.dart';
import '../widgets/milestone_popup.dart';
import 'add_habit_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final habits = ref.watch(habitListProvider);
    final quote = QuoteService.getRandomQuote();
    final isDarkMode = Brightness.dark == Theme.of(context).brightness;

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          expandedHeight: 200,
          floating: false,
          pinned: true,
          backgroundColor: Colors.transparent,
          flexibleSpace: FlexibleSpaceBar(
            background: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF0D47A1), Color(0xFF1976D2)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.only(left: 24, right: 24, top: 100),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_getGreeting(), style: GoogleFonts.outfit(color: Colors.white70, fontSize: 18)),
                        Text('Let\'s crush it!', style: GoogleFonts.outfit(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            IconButton(
              icon: Icon(isDarkMode ? Icons.light_mode : Icons.dark_mode, color: Colors.white),
              onPressed: () {
                HapticFeedback.selectionClick();
                ref.read(themeProvider.notifier).toggleTheme();
              },
            ),
          ],
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildQuoteCard(quote),
                const SizedBox(height: 32),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Today\'s Habits', style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.bold)),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(color: const Color(0xFF0D47A1).withValues(alpha: 0.1), borderRadius: BorderRadius.circular(20)),
                      child: Text('${habits.length} total', style: GoogleFonts.outfit(color: const Color(0xFF0D47A1), fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                habits.isEmpty
                    ? _buildEmptyState(context)
                    : ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: habits.length,
                        itemBuilder: (context, index) {
                          return PremiumHabitCard(habit: habits[index]);
                        },
                      ),
                const SizedBox(height: 120),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildQuoteCard(Map<String, String> quote) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFFFF9800).withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFFF9800).withValues(alpha: 0.2)),
      ),
      child: Column(
        children: [
          const Icon(Icons.format_quote, color: Color(0xFFFF9800), size: 32),
          const SizedBox(height: 8),
          Text('"${quote['quote']}"', textAlign: TextAlign.center, style: GoogleFonts.outfit(fontSize: 16, fontStyle: FontStyle.italic, color: Colors.orange.shade900)),
          const SizedBox(height: 12),
          Text('- ${quote['author']}', style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.orange.shade800)),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 20, offset: const Offset(0, 10))],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(color: Colors.blue.shade50, shape: BoxShape.circle),
            child: Icon(Icons.rocket_launch_rounded, size: 64, color: Colors.blue.shade600),
          ),
          const SizedBox(height: 24),
          Text('Start Your Journey', style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black87)),
          const SizedBox(height: 12),
          Text('Greatness is built through consistency. Add your first habit today and start building momentum.',
            textAlign: TextAlign.center,
            style: GoogleFonts.outfit(color: Colors.grey.shade600, fontSize: 14, height: 1.5),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () {
               HapticFeedback.lightImpact();
               Navigator.push(context, MaterialPageRoute(builder: (_) => const AddHabitScreen()));
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0D47A1),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
              elevation: 4,
            ),
            child: Text('Create Habit', style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 16)),
          )
        ],
      ),
    );
  }
}

class PremiumHabitCard extends ConsumerStatefulWidget {
  final dynamic habit;
  const PremiumHabitCard({super.key, required this.habit});

  @override
  ConsumerState<PremiumHabitCard> createState() => _PremiumHabitCardState();
}

class _PremiumHabitCardState extends ConsumerState<PremiumHabitCard> with SingleTickerProviderStateMixin {
  bool _isPressed = false;
  late AnimationController _animController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(vsync: this, duration: const Duration(milliseconds: 150));
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final habit = widget.habit;
    final isDone = habit.lastCompletedAt?.day == DateTime.now().day &&
                   habit.lastCompletedAt?.month == DateTime.now().month &&
                   habit.lastCompletedAt?.year == DateTime.now().year;

    double weekProgress = (habit.currentStreak % habit.weeklyTarget) / habit.weeklyTarget;
    if (weekProgress == 0 && habit.currentStreak > 0) weekProgress = 1.0;

    return GestureDetector(
      onTapDown: (_) => _animController.forward(),
      onTapUp: (_) => _animController.reverse(),
      onTapCancel: () => _animController.reverse(),
      child: AnimatedBuilder(
        animation: _scaleAnimation,
        builder: (context, child) => Transform.scale(
          scale: _scaleAnimation.value,
          child: child,
        ),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 400),
          margin: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            color: isDone ? Color(habit.colorValue).withValues(alpha: 0.1) : Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: isDone ? Color(habit.colorValue).withValues(alpha: 0.2) : Colors.black.withValues(alpha: 0.06),
                blurRadius: 15, offset: const Offset(0, 8),
              )
            ],
            border: Border.all(color: isDone ? Color(habit.colorValue).withValues(alpha: 0.3) : Colors.transparent),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Color(habit.colorValue).withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(IconData(habit.iconCodePoint, fontFamily: 'MaterialIcons'), color: Color(habit.colorValue), size: 28),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 300),
                        style: GoogleFonts.outfit(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: isDone ? Colors.grey : (Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black87),
                          decoration: isDone ? TextDecoration.lineThrough : null,
                        ),
                        child: Text(habit.name),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.local_fire_department, size: 14, color: Colors.orange),
                          const SizedBox(width: 4),
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 300),
                            transitionBuilder: (child, anim) => SizeTransition(sizeFactor: anim, child: FadeTransition(opacity: anim, child: child)),
                            child: Text('${habit.currentStreak} day streak', key: ValueKey(habit.currentStreak), style: GoogleFonts.outfit(fontSize: 12, color: Colors.grey)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: TweenAnimationBuilder<double>(
                           tween: Tween<double>(begin: 0, end: weekProgress),
                           duration: const Duration(milliseconds: 800),
                           curve: Curves.easeOutCubic,
                           builder: (context, value, _) => LinearProgressIndicator(
                             value: value,
                             minHeight: 6,
                             backgroundColor: Colors.grey.shade200,
                             color: Color(habit.colorValue),
                           ),
                        ),
                      )
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Column(
                  children: [
                    GestureDetector(
                      onTap: () async {
                        if (isDone) return;
                        // Capture context before any await
                        final ctx = context;
                        HapticFeedback.lightImpact();
                        setState(() => _isPressed = true);
                        await Future.delayed(const Duration(milliseconds: 150));
                        await ref.read(habitListProvider.notifier).completeHabit(habit.id, DateTime.now());

                        if (!mounted) return;
                        setState(() => _isPressed = false);

                        final h = ref.read(habitListProvider).firstWhere((h) => h.id == habit.id);
                        if ([7, 14, 21, 50, 100].contains(h.currentStreak)) {
                          HapticFeedback.mediumImpact();
                          showDialog(context: ctx, builder: (_) => MilestonePopup(title: h.name, streak: h.currentStreak));
                        }
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        curve: Curves.easeOutBack,
                        width: 48, height: 48,
                        transform: _isPressed
                            ? (Matrix4.diagonal3Values(0.9, 0.9, 1.0))
                            : Matrix4.identity(),
                        decoration: BoxDecoration(
                          color: isDone ? Color(habit.colorValue) : Colors.transparent,
                          shape: BoxShape.circle,
                          border: Border.all(color: isDone ? Color(habit.colorValue) : Colors.grey.shade300, width: 2),
                        ),
                        child: AnimatedOpacity(
                          duration: const Duration(milliseconds: 200),
                          opacity: isDone ? 1.0 : 0.0,
                          child: const Icon(Icons.check, color: Colors.white),
                        ),
                      ),
                    ),
                    if (!isDone && habit.freezesUsedThisWeek == 0)
                      Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: GestureDetector(
                           onTap: () {
                             HapticFeedback.lightImpact();
                             ref.read(habitListProvider.notifier).skipHabit(habit.id);
                           },
                           child: Text('Freeze', style: GoogleFonts.outfit(fontSize: 12, color: Colors.orange, fontWeight: FontWeight.bold)),
                        ),
                      )
                  ],
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
