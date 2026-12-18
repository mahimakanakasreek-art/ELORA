import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/habit_model.dart';

class HabitCard extends StatelessWidget {
  final HabitModel habit;
  final VoidCallback? onToggle;
  final ValueChanged<double>? onLogAmount;
  final VoidCallback? onTap;
  final bool showStreak;

  const HabitCard({
    super.key,
    required this.habit,
    this.onToggle,
    this.onLogAmount,
    this.onTap,
    this.showStreak = true,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isCompleted = habit.isCompletedToday;
    final habitColor = habit.color;
    final streak = habit.currentStreak;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
        padding: const EdgeInsets.only(right: 14),
        decoration: BoxDecoration(
          color: isCompleted
              ? habitColor.withOpacity(0.08)
              : colorScheme.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isCompleted
                ? habitColor.withOpacity(0.35)
                : colorScheme.outline.withOpacity(0.45),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 5,
              height: 72,
              decoration: BoxDecoration(
                color: habitColor,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(14),
                  bottomLeft: Radius.circular(14),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Text(habit.emoji, style: const TextStyle(fontSize: 24)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          habit.name,
                          style: GoogleFonts.raleway(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: colorScheme.onSurface,
                            decoration:
                                isCompleted ? TextDecoration.lineThrough : null,
                            decorationColor:
                                colorScheme.onSurface.withOpacity(0.4),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (habit.isPaused)
                        Container(
                          margin: const EdgeInsets.only(left: 6),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: colorScheme.outline.withOpacity(0.25),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text(
                            'Paused',
                            style: TextStyle(fontSize: 10),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      if (habit.type != HabitType.yesNo) ...[
                        Text(
                          '${habit.completionAmountOn(DateTime.now()).toStringAsFixed(0)}/${habit.target.toStringAsFixed(0)} ${habit.unit}',
                          style: GoogleFonts.lato(
                            fontSize: 11,
                            color: habitColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (showStreak && streak > 0)
                          const Text('  •  ', style: TextStyle(fontSize: 11)),
                      ],
                      if (showStreak && streak > 0) ...[
                        const Text('🔥', style: TextStyle(fontSize: 11)),
                        const SizedBox(width: 3),
                        Text(
                          '$streak day streak',
                          style: GoogleFonts.lato(
                            fontSize: 11,
                            color: colorScheme.onSurface.withOpacity(0.55),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            _buildProgressIndicator(context, isCompleted, habitColor),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressIndicator(
      BuildContext context, bool isCompleted, Color color) {
    if (habit.type == HabitType.yesNo) {
      return GestureDetector(
        onTap: onToggle,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isCompleted ? color : Colors.transparent,
            border: Border.all(
              color: isCompleted ? color : color.withOpacity(0.45),
              width: 2,
            ),
          ),
          child: isCompleted
              ? const Icon(Icons.check_rounded, size: 17, color: Colors.white)
              : null,
        ),
      );
    }

    final amount = habit.completionAmountOn(DateTime.now());
    final pct = habit.target > 0 ? (amount / habit.target).clamp(0.0, 1.0) : 0.0;
    return GestureDetector(
      onTap: () {
        if (onLogAmount != null) {
          _showAmountDialog(context, amount);
        } else {
          onToggle?.call();
        }
      },
      child: SizedBox(
        width: 44,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 28,
              height: 28,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CircularProgressIndicator(
                    value: pct,
                    strokeWidth: 3,
                    backgroundColor: color.withOpacity(0.15),
                    color: color,
                  ),
                  if (isCompleted)
                    Icon(Icons.check_rounded, size: 14, color: color)
                  else
                    Icon(Icons.add_rounded, size: 14, color: color),
                ],
              ),
            ),
            const SizedBox(height: 2),
            Text(
              '${amount.toInt()}/${habit.target.toInt()}',
              style: TextStyle(fontSize: 9, color: color, fontWeight: FontWeight.w600),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  void _showAmountDialog(BuildContext context, double current) {
    final ctrl = TextEditingController(
      text: current > 0 ? current.toStringAsFixed(0) : habit.target.toStringAsFixed(0),
    );
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text('${habit.emoji} ${habit.name}'),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          autofocus: true,
          decoration: InputDecoration(
            labelText: 'Progress (${habit.unit})',
            helperText: 'Target: ${habit.target.toStringAsFixed(0)} ${habit.unit}',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final val = double.tryParse(ctrl.text.trim()) ?? habit.target;
              Navigator.pop(ctx);
              onLogAmount?.call(val);
            },
            child: const Text('Log Progress'),
          ),
        ],
      ),
    );
  }
}
