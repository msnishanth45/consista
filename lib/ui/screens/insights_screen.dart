import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../models/habit.dart';
import '../../providers/habit_provider.dart';
import '../widgets/skeleton_loader.dart';

class InsightsScreen extends ConsumerWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final habits = ref.watch(habitListProvider);
    final score = ref.watch(consistencyScoreProvider);
    final level = ref.watch(consistencyLevelProvider);
    final patterns = ref.watch(missedPatternsProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text('Insights', style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: Colors.black87)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
      ),
      body: FutureBuilder(
        future: Future.delayed(const Duration(milliseconds: 600)),
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
             return const Padding(
               padding: EdgeInsets.symmetric(horizontal: 24, vertical: 16),
               child: InsightsSkeleton(),
             );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildLevelCard(score, level),
                const SizedBox(height: 32),
                Text('Missed Day Patterns', style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                 _buildPatternsChart(patterns),
                const SizedBox(height: 32),
                Text('Habit Weights', style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                _buildWeightsList(habits),
                 const SizedBox(height: 100), // padding
              ],
            ),
          );
        }
      ),
    );
  }

  Widget _buildLevelCard(double score, String level) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [Color(0xFF0D47A1), Color(0xFF1976D2)]),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(color: Color(0xFF0D47A1).withValues(alpha: 0.3), blurRadius: 15, offset: Offset(0, 10))
        ]
      ),
      child: Column(
        children: [
          Text('Consistency Level', style: GoogleFonts.outfit(color: Colors.white70)),
          const SizedBox(height: 8),
          Text(level.toUpperCase(), style: GoogleFonts.outfit(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold, letterSpacing: 2)),
          const SizedBox(height: 16),
          Row(
             mainAxisAlignment: MainAxisAlignment.spaceBetween,
             children: [
               Text('Score', style: GoogleFonts.outfit(color: Colors.white70)),
               Text('${score.toStringAsFixed(1)} points', style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold)),
             ],
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: score / 100, // Normalized
            backgroundColor: Colors.white24,
            color: const Color(0xFFFF9800),
            borderRadius: BorderRadius.circular(4),
          )
        ],
      ),
    );
  }

  Widget _buildPatternsChart(Map<int, int> patterns) {
    final Map<int, String> dayNames = {1: 'Mon', 2: 'Tue', 3: 'Wed', 4: 'Thu', 5: 'Fri', 6: 'Sat', 7: 'Sun'};
    double maxY = patterns.values.fold(0.0, (max, v) => v > max ? v.toDouble() : max) + 2;

    return Container(
      height: 250,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: BarChart(
        BarChartData(
          maxY: maxY == 2 ? 10 : maxY,
          barGroups: [
            for (int i = 1; i <= 7; i++)
              BarChartGroupData(
                x: i,
                barRods: [
                  BarChartRodData(
                    toY: (patterns[i] ?? 0).toDouble(),
                    color: Colors.red.shade400,
                    width: 20,
                    borderRadius: BorderRadius.circular(4),
                  )
                ]
              )
          ],
          titlesData: FlTitlesData(
            show: true,
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text(dayNames[value.toInt()]!, style: GoogleFonts.outfit(fontSize: 10, color: Colors.grey.shade600)),
                  );
                }
              ),
            ),
             leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
             rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
             topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          borderData: FlBorderData(show: false),
          gridData: FlGridData(show: false),
        )
      ),
    );
  }

  Widget _buildWeightsList(List<Habit> habits) {
    if (habits.isEmpty) {
      return Text('No habits yet.', style: GoogleFonts.outfit(color: Colors.grey));
    }
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: habits.length,
      itemBuilder: (context, index) {
        final habit = habits[index];
        final points = _getDifficultyWeight(habit.difficulty);
        return Card(
          elevation: 0,
          margin: const EdgeInsets.only(bottom: 8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: Colors.grey.shade200),
          ),
          child: ListTile(
            leading: Icon(
              IconData(habit.iconCodePoint, fontFamily: 'MaterialIcons'),
              color: Color(habit.colorValue),
            ),
            title: Text(habit.name, style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
            trailing: Text(
              '+$points pts',
              style: GoogleFonts.outfit(color: Colors.green, fontWeight: FontWeight.bold),
            ),
          ),
        );
      },
    );
  }

  int _getDifficultyWeight(HabitDifficulty diff) {
    switch (diff) {
      case HabitDifficulty.hard: return 3;
      case HabitDifficulty.medium: return 2;
      case HabitDifficulty.easy: return 1;
    }
  }
}
