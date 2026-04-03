import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/habit.dart';
import '../../providers/habit_provider.dart';
import '../widgets/consistency_scaffold.dart';

class AddHabitScreen extends ConsumerStatefulWidget {
  const AddHabitScreen({super.key});

  @override
  ConsumerState<AddHabitScreen> createState() => _AddHabitScreenState();
}

class _AddHabitScreenState extends ConsumerState<AddHabitScreen> {
  final _nameController = TextEditingController();
  HabitFrequency _frequency = HabitFrequency.daily;
  HabitDifficulty _difficulty = HabitDifficulty.easy;
  HabitCategory _category = HabitCategory.custom;
  int _weeklyTarget = 7;
  int _colorValue = 0xFF0D47A1; // Default Blue
  int _iconCodePoint = 0xe5fc; // Star Default
  TimeOfDay? _reminderTime;

  final List<Color> _predefinedColors = const [
    Color(0xFF0D47A1), // Blue
    Color(0xFFFF9800), // Orange
    Color(0xFF4CAF50), // Green
    Color(0xFFE91E63), // Pink
    Color(0xFF9C27B0), // Purple
  ];

  @override
  Widget build(BuildContext context) {
    return ConsistencyScaffold(
      title: 'Add New Habit',
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('What do you want to achieve?', style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                hintText: 'e.g. Morning Meditation',
                filled: true,
                fillColor: Colors.grey.shade100,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 24),
            Text('Category', style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            _buildCategorySelector(),
            const SizedBox(height: 24),
            Text('Weekly Target: $_weeklyTarget Days/Week', style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold)),
            Slider(
              value: _weeklyTarget.toDouble(),
              min: 1, max: 7, divisions: 6,
              activeColor: Color(_colorValue),
              onChanged: (val) => setState(() => _weeklyTarget = val.toInt()),
            ),
            const SizedBox(height: 24),
            Text('Color Theme', style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            _buildColorSelector(),
            const SizedBox(height: 24),
            Text('Difficulty Level', style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            _buildDifficultySelector(),
            const SizedBox(height: 32),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('Smart Reminder Time', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
              subtitle: Text(_reminderTime == null ? 'Not set' : _reminderTime!.format(context)),
              trailing: IconButton(
                onPressed: () async {
                  final time = await showTimePicker(context: context, initialTime: TimeOfDay.now());
                  if (time != null) setState(() => _reminderTime = time);
                },
                icon: Icon(Icons.access_time, color: Color(_colorValue)),
              ),
            ),
            const SizedBox(height: 48),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _saveHabit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(_colorValue),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 6,
                ),
                child: Text('Save Habit', style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(height: 100), // Spacing
          ],
        ),
      ),
    );
  }

  void _saveHabit() {
    if (_nameController.text.isEmpty) return;
    DateTime? reminderDateTime;
    if (_reminderTime != null) {
      final now = DateTime.now();
      reminderDateTime = DateTime(now.year, now.month, now.day, _reminderTime!.hour, _reminderTime!.minute);
    }
    ref.read(habitListProvider.notifier).addHabit(
      name: _nameController.text,
      frequency: _frequency,
      difficulty: _difficulty,
      category: _category,
      weeklyTarget: _weeklyTarget,
      colorValue: _colorValue,
      iconCodePoint: _getCategoryIcon(_category).codePoint,
      reminderTime: reminderDateTime,
    );
    Navigator.pop(context);
  }

  IconData _getCategoryIcon(HabitCategory cat) {
    switch(cat) {
      case HabitCategory.fitness: return Icons.fitness_center;
      case HabitCategory.learning: return Icons.book;
      case HabitCategory.health: return Icons.favorite;
      case HabitCategory.work: return Icons.work;
      case HabitCategory.custom: return Icons.star;
    }
  }

  Widget _buildCategorySelector() {
    return Wrap(
      spacing: 8, runSpacing: 8,
      children: HabitCategory.values.map((c) {
        final isSelected = _category == c;
        return ActionChip(
          label: Text(c.toString().split('.').last.toUpperCase(), style: GoogleFonts.outfit(color: isSelected ? Colors.white : Colors.black87, fontWeight: FontWeight.bold, fontSize: 12)),
          backgroundColor: isSelected ? Color(_colorValue) : Colors.grey.shade200,
          onPressed: () => setState(() => _category = c),
        );
      }).toList(),
    );
  }

  Widget _buildColorSelector() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: _predefinedColors.map((color) {
        final isSelected = _colorValue == color.value;
        return GestureDetector(
          onTap: () => setState(() => _colorValue = color.value),
          child: Container(
            width: 40, height: 40,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: isSelected ? Border.all(color: Colors.black87, width: 3) : null,
              boxShadow: isSelected ? [BoxShadow(color: color.withValues(alpha: 0.5), blurRadius: 10)] : [],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildDifficultySelector() {
    return Row(
      children: HabitDifficulty.values.map((d) {
        final isSelected = _difficulty == d;
        return Expanded(
          child: GestureDetector(
            onTap: () => setState(() => _difficulty = d),
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: isSelected ? Color(_colorValue).withValues(alpha: 0.78) : Colors.grey.shade100,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                d.toString().split('.').last.toUpperCase(),
                textAlign: TextAlign.center,
                style: GoogleFonts.outfit(
                  color: isSelected ? Colors.white : Colors.black87,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
