import 'package:material_ui/material_ui.dart';

import '../../../core/dates.dart';
import '../../../layout/layout.dart';
import '../models/habit.dart';

class HabitCard extends StatelessWidget {
  const HabitCard({
    super.key,
    required this.habit,
    required this.onCheckIn,
    required this.onUndo,
    required this.onToggleDay,
    this.onOpen,
    this.challengeLabel,
  });

  final Habit habit;

  /// Tapped the big check button. [origin] is the button's center on screen,
  /// for aiming the confetti.
  final void Function(Offset origin) onCheckIn;

  /// Long-pressed the check button: take back today's last check-in.
  final VoidCallback onUndo;

  /// Tapped one of the 7-day dots (including today's).
  final ValueChanged<DateTime> onToggleDay;
  final VoidCallback? onOpen;

  /// e.g. "Day 2/3", shown as a small badge when a challenge is running.
  final String? challengeLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final today = currentDay();
    final count = habit.countOn(today);
    final streak = habit.currentStreak;
    final last7 = [for (var i = 6; i >= 0; i--) addDays(today, -i)];
    final challengeLabel = this.challengeLabel;

    return AppCard(
      onTap: onOpen,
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
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: .center,
                      children: [
                        Row(
                          mainAxisSize: .min,
                          children: [
                            Icon(
                              Icons.local_fire_department,
                              size: 16,
                              color: streak > 0
                                  ? Colors.deepOrange
                                  : theme.colorScheme.outline,
                            ),
                            const SizedBox(width: 2),
                            Text(
                              '$streak day streak',
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                        if (habit.kind == HabitKind.count)
                          Text(
                            '$count/${habit.target} today',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: habit.color,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        if (challengeLabel != null)
                          _Badge(
                            icon: Icons.emoji_events,
                            label: challengeLabel,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              _CheckButton(
                habit: habit,
                count: count,
                onTap: onCheckIn,
                onLongPress: onUndo,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: .spaceBetween,
            children: [
              for (final day in last7)
                _DayDot(
                  label: weekdayLetters[day.weekday - 1],
                  progress: habit.progressOn(day),
                  isToday: day == today,
                  color: habit.color,
                  onTap: () => onToggleDay(day),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      decoration: BoxDecoration(
        color: theme.colorScheme.tertiaryContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: .min,
        children: [
          Icon(icon, size: 12, color: theme.colorScheme.onTertiaryContainer),
          const SizedBox(width: 3),
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onTertiaryContainer,
            ),
          ),
        ],
      ),
    );
  }
}

/// The big round button: a check for once-a-day habits, a filling ring with
/// a counter for multi-check-in habits. Pops when it gains a check-in.
class _CheckButton extends StatefulWidget {
  const _CheckButton({
    required this.habit,
    required this.count,
    required this.onTap,
    required this.onLongPress,
  });

  final Habit habit;
  final int count;
  final void Function(Offset origin) onTap;
  final VoidCallback onLongPress;

  @override
  State<_CheckButton> createState() => _CheckButtonState();
}

class _CheckButtonState extends State<_CheckButton>
    with SingleTickerProviderStateMixin {
  late final _pop = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 450),
  );
  late final _scale = TweenSequence([
    TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.28), weight: 30),
    TweenSequenceItem(
      tween: Tween(
        begin: 1.28,
        end: 1.0,
      ).chain(CurveTween(curve: Curves.elasticOut)),
      weight: 70,
    ),
  ]).animate(_pop);

  @override
  void didUpdateWidget(_CheckButton old) {
    super.didUpdateWidget(old);
    if (widget.count > old.count) _pop.forward(from: 0);
  }

  @override
  void dispose() {
    _pop.dispose();
    super.dispose();
  }

  void _handleTap() {
    final box = context.findRenderObject() as RenderBox?;
    final origin = box == null
        ? Offset.zero
        : box.localToGlobal(box.size.center(Offset.zero));
    widget.onTap(origin);
  }

  @override
  Widget build(BuildContext context) {
    final habit = widget.habit;
    final color = habit.color;
    final done = widget.count >= habit.target;
    final isCount = habit.kind == HabitKind.count;

    final String label;
    if (isCount) {
      label = done
          ? '${habit.name}: done, ${widget.count} of ${habit.target}'
          : '${habit.name}: add one, ${widget.count} of ${habit.target}';
    } else {
      label = done ? 'Mark not done' : 'Mark done';
    }

    return Semantics(
      button: true,
      label: label,
      onLongPressHint: 'Undo last check-in',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        // Daily habits toggle on tap; counted ones add one and undo on hold.
        onTap: !isCount && done ? widget.onLongPress : _handleTap,
        onLongPress: widget.onLongPress,
        child: ScaleTransition(
          scale: _scale,
          child: SizedBox(
            width: 52,
            height: 52,
            child: Stack(
              alignment: .center,
              children: [
                if (isCount)
                  SizedBox.expand(
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(end: habit.progressOn(DateTime.now())),
                      duration: const Duration(milliseconds: 300),
                      builder: (_, v, _) => CircularProgressIndicator(
                        value: v,
                        strokeWidth: 4,
                        strokeCap: .round,
                        color: color,
                        backgroundColor: color.withValues(alpha: 0.15),
                      ),
                    ),
                  ),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: isCount ? 40 : 48,
                  height: isCount ? 40 : 48,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: done ? color : Colors.transparent,
                    border: isCount ? null : Border.all(color: color, width: 2),
                  ),
                  alignment: .center,
                  child: done
                      ? const Icon(Icons.check, color: Colors.white)
                      : isCount
                      ? Text(
                          '+1',
                          style: TextStyle(
                            color: color,
                            fontWeight: FontWeight.bold,
                          ),
                        )
                      : Icon(Icons.check, color: color.withValues(alpha: 0.4)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DayDot extends StatelessWidget {
  const _DayDot({
    required this.label,
    required this.progress,
    required this.isToday,
    required this.color,
    required this.onTap,
  });

  final String label;

  /// 0 = nothing, 1 = done; in between for partly-done counted habits.
  final double progress;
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
              color: progress >= 1
                  ? color
                  : color.withValues(alpha: 0.08 + 0.4 * progress),
            ),
            child: progress >= 1
                ? const Icon(Icons.check, size: 16, color: Colors.white)
                : null,
          ),
        ],
      ),
    );
  }
}
