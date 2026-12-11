import 'package:material_ui/material_ui.dart';

import '../../../app/app_store.dart';
import '../../../core/dates.dart';
import '../../../layout/layout.dart';
import '../../challenges/widgets/challenge_banner.dart';
import '../models/habit.dart';
import '../widgets/add_habit_sheet.dart';

/// One habit's history: stats, a calendar heatmap, its challenge, and a log
/// of every check-in.
class HabitDetailScreen extends StatelessWidget {
  const HabitDetailScreen({super.key, required this.habitId});

  final String habitId;

  Future<void> _edit(BuildContext context, Habit habit) async {
    final store = AppScope.read(context);
    final updated = await showHabitSheet(context, existing: habit);
    if (updated != null) store.replaceHabit(updated);
  }

  Future<void> _delete(BuildContext context, Habit habit) async {
    final store = AppScope.read(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete "${habit.name}"?'),
        content: const Text('Its history and challenges will be removed.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    Navigator.pop(context);
    store.deleteHabit(habit);
  }

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final habit = store.habitById(habitId);
    // The habit can disappear while this screen is closing after a delete.
    if (habit == null) return const Scaffold();

    final theme = Theme.of(context);
    final challenge = store.currentChallengeFor(habit);
    final trophies = store.trophies.where((t) => t.$2.id == habit.id).toList();
    final recent = habit.log.reversed.take(30).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(habit.name),
        actions: [
          IconButton(
            tooltip: 'Edit',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => _edit(context, habit),
          ),
          IconButton(
            tooltip: 'Delete',
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _delete(context, habit),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: habit.color.withValues(alpha: 0.15),
                foregroundColor: habit.color,
                child: Icon(habit.icon, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: .start,
                  children: [
                    Text(
                      habit.frequencyLabel,
                      style: theme.textTheme.titleMedium,
                    ),
                    Text(
                      habit.reminder == null
                          ? 'No reminder'
                          : 'Reminder at ${formatTimeOfDay(habit.reminder!)}',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.7,
            children: [
              StatTile(
                icon: Icons.local_fire_department,
                color: Colors.deepOrange,
                value: '${habit.currentStreak}',
                label: 'Current streak',
              ),
              StatTile(
                icon: Icons.workspace_premium,
                color: Colors.amber.shade700,
                value: '${habit.bestStreak}',
                label: 'Best streak',
              ),
              StatTile(
                icon: Icons.insights,
                color: habit.color,
                value: '${(habit.completionRate(30) * 100).round()}%',
                label: 'Last 30 days',
              ),
              StatTile(
                icon: Icons.check_circle,
                color: habit.color,
                value: '${habit.totalCheckIns}',
                label: 'Total check-ins',
              ),
            ],
          ),
          const SectionHeader('Consistency'),
          AppCard(
            child: DayHeatmap(color: habit.color, valueFor: habit.progressOn),
          ),
          SectionHeader(
            'Challenge',
            trailing: trophies.isEmpty
                ? null
                : Text(
                    '🏆 × ${trophies.length}',
                    style: theme.textTheme.labelLarge,
                  ),
          ),
          if (challenge != null)
            ChallengeBanner(challenge: challenge, habit: habit)
          else
            AppCard(
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      trophies.isEmpty
                          ? 'Do ${habit.name} ${store.nextChallengeDaysFor(habit)} days in a row to earn a trophy.'
                          : 'Level up: try ${store.nextChallengeDaysFor(habit)} days in a row.',
                    ),
                  ),
                  const SizedBox(width: 12),
                  FilledButton.tonal(
                    onPressed: () => pickChallenge(context, habit: habit),
                    child: const Text('Start'),
                  ),
                ],
              ),
            ),
          if (trophies.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (c, _) in trophies)
                  Chip(
                    avatar: const Icon(Icons.emoji_events, size: 18),
                    label: Text('${c.days} days · ${formatDay(c.endDate)}'),
                  ),
              ],
            ),
          ],
          const SectionHeader('History'),
          if (recent.isEmpty)
            const Text('No check-ins yet. Your log will show up here.')
          else
            AppCard(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(
                children: [
                  for (final t in recent)
                    ListTile(
                      dense: true,
                      leading: Icon(Icons.check, color: habit.color),
                      title: Text(formatDay(t)),
                      trailing: Text(formatTime(t)),
                    ),
                ],
              ),
            ),
          if (habit.log.length > recent.length)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                'Showing the latest ${recent.length} of ${habit.log.length}.',
                textAlign: .center,
                style: theme.textTheme.bodySmall,
              ),
            ),
        ],
      ),
    );
  }
}
