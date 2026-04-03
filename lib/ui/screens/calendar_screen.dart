import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../providers/habit_provider.dart';
import '../widgets/skeleton_loader.dart';

class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({super.key});

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  DateTime _focusedMonth = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final repository = ref.watch(habitRepositoryProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text('Calendar', style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: Colors.black87)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.today, color: Colors.black87),
            onPressed: () => setState(() => _focusedMonth = DateTime.now()),
          ),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: _buildMonthSelector(),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: _buildCalendarGrid(repository),
            ),
          ),
          SliverToBoxAdapter(
             child: const SizedBox(height: 24),
          ),
          SliverToBoxAdapter(
             child: Padding(
               padding: const EdgeInsets.symmetric(horizontal: 24.0),
               child: Text(
                 'Legend',
                 style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 18),
               ),
             )
          ),
          SliverToBoxAdapter(
             child: Padding(
               padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12),
               child: Row(
                 mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                 children: [
                   _buildLegendItem(Colors.green.shade400, 'Perfect'),
                   _buildLegendItem(Colors.orange.shade400, 'Partial'),
                   _buildLegendItem(Colors.red.shade400, 'Missed'),
                   _buildLegendItem(Colors.grey.shade300, 'Future'),
                 ],
               ),
             )
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 100)), // Space for bottom nav
        ],
      ),
    );
  }

  Widget _buildLegendItem(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 12, height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(label, style: GoogleFonts.outfit(fontSize: 12, color: Colors.grey.shade700)),
      ],
    );
  }

  Widget _buildMonthSelector() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left),
            onPressed: () {
              setState(() {
                _focusedMonth = DateTime(_focusedMonth.year, _focusedMonth.month - 1);
              });
            },
          ),
          Text(
            DateFormat('MMMM yyyy').format(_focusedMonth),
            style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right),
            onPressed: () {
              setState(() {
                _focusedMonth = DateTime(_focusedMonth.year, _focusedMonth.month + 1);
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCalendarGrid(dynamic repository) {
    final habits = ref.watch(habitListProvider);
    if (habits.isEmpty) return const SizedBox();

    return FutureBuilder(
      future: Future.delayed(const Duration(milliseconds: 600)), // Artificial premium load
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const CalendarSkeleton();
        }

        final daysInMonth = DateTime(_focusedMonth.year, _focusedMonth.month + 1, 0).day;
        final firstDayOfMonth = DateTime(_focusedMonth.year, _focusedMonth.month, 1);
        final firstWeekday = firstDayOfMonth.weekday; // 1=Mon, 7=Sun

        final entriesThisMonth = repository.getEntriesForMonth(_focusedMonth);

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
          ),
      itemCount: daysInMonth + firstWeekday - 1,
      itemBuilder: (context, index) {
        if (index < firstWeekday - 1) {
          return const SizedBox();
        }

        final day = index - firstWeekday + 2;
        final currentDate = DateTime(_focusedMonth.year, _focusedMonth.month, day);
        
        // Calculate status
        final isFuture = currentDate.isAfter(DateTime.now());
        
        int completions = 0;
        int activeHabits = habits.where((h) => !h.createdAt.isAfter(currentDate)).length;

        for (var entry in entriesThisMonth) {
          if (entry.date.day == day && entry.date.month == _focusedMonth.month && entry.date.year == _focusedMonth.year && entry.isCompleted) {
            completions++;
          }
        }

        Color dayColor = Colors.grey.shade200;
        if (isFuture) {
           dayColor = Colors.grey.shade100;
        } else if (activeHabits == 0) {
           dayColor = Colors.grey.shade300; // No habits
        } else if (completions == activeHabits) {
           dayColor = Colors.green.shade400;
        } else if (completions > 0) {
           dayColor = Colors.orange.shade400;
        } else {
           dayColor = Colors.red.shade400;
        }

        return GestureDetector(
          onTap: () {
            // Show details of the day
             _showDayDetailsContext(currentDate, completions, activeHabits);
          },
          child: Container(
            decoration: BoxDecoration(
              color: dayColor,
              borderRadius: BorderRadius.circular(12),
              border: currentDate.day == DateTime.now().day && currentDate.month == DateTime.now().month && currentDate.year == DateTime.now().year 
                  ? Border.all(color: Colors.blue.shade900, width: 2)
                  : null,
            ),
            alignment: Alignment.center,
            child: Text(
              '$day',
              style: GoogleFonts.outfit(
                color: isFuture ? Colors.grey.shade400 : Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        );
      },
    ); // close GridView.builder
      }, // close FutureBuilder.builder
    ); // close FutureBuilder
  }

  void _showDayDetailsContext(DateTime date, int completions, int active) {
     ScaffoldMessenger.of(context).hideCurrentSnackBar();
     ScaffoldMessenger.of(context).showSnackBar(
       SnackBar(
         content: Text('${DateFormat('MMM d, yyyy').format(date)}: $completions / $active habits completed',
          style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold)),
         behavior: SnackBarBehavior.floating,
         backgroundColor: Colors.blueGrey.shade800,
         duration: const Duration(seconds: 2),
       )
     );
  }
}
