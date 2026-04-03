import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class WeeklySummaryPopup extends StatelessWidget {
  final double completionPercentage;
  final String bestHabitName;
  final String highestStreak;

  const WeeklySummaryPopup({
    super.key,
    required this.completionPercentage,
    required this.bestHabitName,
    required this.highestStreak,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      elevation: 0,
      backgroundColor: Colors.transparent,
      child: _buildDialogContent(context),
    );
  }

  Widget _buildDialogContent(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        shape: BoxShape.rectangle,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 20, offset: Offset(0, 10))],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: Colors.blue.shade50, shape: BoxShape.circle),
            child: const Icon(Icons.star, size: 48, color: Color(0xFF0D47A1)),
          ),
          const SizedBox(height: 24),
          Text('Weekly Summary', style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(
            completionPercentage > 50 ? 'Great job this week! Keep the momentum going.' : 'A new week is a fresh start. You got this!',
            textAlign: TextAlign.center,
            style: GoogleFonts.outfit(fontSize: 14, color: Colors.grey.shade600, height: 1.5),
          ),
          const SizedBox(height: 24),
          _buildStatRow('Completion Rate', '${completionPercentage.toStringAsFixed(0)}%', Icons.pie_chart, Colors.purple),
          const SizedBox(height: 12),
          _buildStatRow('Best Habit', bestHabitName, Icons.emoji_events, Colors.orange),
          const SizedBox(height: 12),
          _buildStatRow('Longest Streak', highestStreak, Icons.local_fire_department, Colors.red),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0D47A1),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
              ),
              child: Text('Let\'s Go', style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildStatRow(String label, String val, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(color: Colors.grey.shade50, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey.shade200)),
      child: Row(
         children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 12),
            Expanded(child: Text(label, style: GoogleFonts.outfit(color: Colors.grey.shade700))),
            Text(val, style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: Colors.black87)),
         ],
      ),
    );
  }
}
