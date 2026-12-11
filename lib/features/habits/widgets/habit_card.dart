import 'package:material_ui/material_ui.dart';

import '../../../layout/layout.dart';
import '../models/habit.dart';

const _weekdayLetters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

class HabitCard extends StatelessWidget {
  const HabitCard({super.key, required this.habit, required this.onToggle});

  final Habit habit;

  /// Called with the day the user tapped (today's big button or a past day).
  final ValueChanged<DateTime> onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final today = dateOnly(DateTime.now());
    final doneToday = habit.isDoneOn(today);
    final streak = habit.currentStreak;
    final last7 = [
      for (var i = 6; i >= 0; i--) today.subtract(Duration(days: i)),
    ];

    return AppCard(
      child: Column(
        crossAxisAlignment: .start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: habit.color.withValues(alpha: 0.15),
                foregroundColor: habit.color,
                child: Icon(habit.icon),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: .start,
                  children: [
                    Text(habit.name, style: theme.textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Icon(
                          Icons.local_fire_department,
                          size: 16,
                          color: streak > 0
                              ? Colors.deepOrange
                              : theme.colorScheme.outline,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '$streak day streak',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              _TodayButton(
                done: doneToday,
                color: habit.color,
                onTap: () => onToggle(today),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: .spaceBetween,
            children: [
              for (final day in last7)
                _DayDot(
                  label: _weekdayLetters[day.weekday - 1],
                  done: habit.isDoneOn(day),
                  isToday: day == today,
                  color: habit.color,
                  onTap: () => onToggle(day),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TodayButton extends StatelessWidget {
  const _TodayButton({
    required this.done,
    required this.color,
    required this.onTap,
  });

  final bool done;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: done ? 'Mark not done' : 'Mark done',
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: done ? color : Colors.transparent,
            border: Border.all(color: color, width: 2),
          ),
          child: Icon(
            Icons.check,
            color: done ? Colors.white : color.withValues(alpha: 0.4),
          ),
        ),
      ),
    );
  }
}

class _DayDot extends StatelessWidget {
  const _DayDot({
    required this.label,
    required this.done,
    required this.isToday,
    required this.color,
    required this.onTap,
  });

  final String label;
  final bool done;
  final bool isToday;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              fontWeight: isToday ? FontWeight.bold : null,
              color: isToday ? color : theme.colorScheme.outline,
            ),
          ),
          const SizedBox(height: 4),
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: done ? color : color.withValues(alpha: 0.08),
            ),
          ),
        ],
      ),
    );
  }
}
