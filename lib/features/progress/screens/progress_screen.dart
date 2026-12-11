import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../app/app_store.dart';
import '../../../core/dates.dart';
import '../../../layout/layout.dart';
import '../../habits/models/habit.dart';

/// Accountability: how consistent you've been, trophies won, and a log of
/// everything you've checked in.
class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  /// Share of habits done on [day], counting only habits that existed then.
  static double _dayScore(List<Habit> habits, DateTime day) {
    final existing = habits.where((h) => !h.createdAt.isAfter(day)).toList();
    if (existing.isEmpty) return 0;
    return existing.where((h) => h.isDoneOn(day)).length / existing.length;
  }

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final habits = store.habits;
    final theme = Theme.of(context);
    final today = currentDay();

    if (habits.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Progress'), centerTitle: false),
        body: const EmptyState(
          icon: Icons.insights,
          title: 'Nothing to show yet',
          message: 'Add a habit and check in. Your progress will grow here.',
        ),
      );
    }

    final last14 = [for (var i = 13; i >= 0; i--) addDays(today, -i)];
    final last30 = [for (var i = 29; i >= 0; i--) addDays(today, -i)];
    final perfectDays = last30.where((d) => _dayScore(habits, d) == 1).length;
    final last7 = last14.sublist(7);
    final weekScore =
        last7.map((d) => _dayScore(habits, d)).reduce((a, b) => a + b) / 7;
    final bestStreak = habits.map((h) => h.bestStreak).reduce(math.max);
    final trophies = store.trophies;
    final logDays = [
      for (var i = 0; i < 14; i++)
        if (habits.any((h) => h.countOn(addDays(today, -i)) > 0))
          addDays(today, -i),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Progress'), centerTitle: false),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Row(
            children: [
              Expanded(
                child: StatTile(
                  icon: Icons.calendar_month,
                  value: '${(weekScore * 100).round()}%',
                  label: 'This week',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatTile(
                  icon: Icons.star,
                  color: Colors.amber.shade700,
                  value: '$perfectDays',
                  label: 'Perfect days',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatTile(
                  icon: Icons.local_fire_department,
                  color: Colors.deepOrange,
                  value: '$bestStreak',
                  label: 'Best streak',
                ),
              ),
            ],
          ),
          const SectionHeader('Last 14 days'),
          AppCard(
            child: Column(
              crossAxisAlignment: .start,
              children: [
                Text(
                  'Share of your habits done each day',
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 12),
                BarChart(
                  values: [for (final d in last14) _dayScore(habits, d)],
                  labels: [
                    for (final d in last14) weekdayLetters[d.weekday - 1],
                  ],
                ),
              ],
            ),
          ),
          const SectionHeader('Habits'),
          AppCard(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              children: [
                for (final h in habits)
                  ListTile(
                    leading: Icon(h.icon, color: h.color),
                    title: Text(h.name),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: h.completionRate(30),
                          minHeight: 6,
                          color: h.color,
                          backgroundColor: h.color.withValues(alpha: 0.15),
                        ),
                      ),
                    ),
                    trailing: Text('${(h.completionRate(30) * 100).round()}%'),
                  ),
              ],
            ),
          ),
          const SectionHeader('Trophies'),
          if (trophies.isEmpty)
            const Text('Finish a challenge to earn your first trophy 🏆')
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (c, h) in trophies)
                  Chip(
                    avatar: Icon(
                      Icons.emoji_events,
                      size: 18,
                      color: Colors.amber.shade700,
                    ),
                    label: Text('${c.days}-day ${h.name}'),
                  ),
              ],
            ),
          const SectionHeader('Log'),
          if (logDays.isEmpty)
            const Text('No check-ins in the last two weeks.')
          else
            for (final day in logDays) ...[
              Padding(
                padding: const EdgeInsets.only(top: 8, bottom: 4),
                child: Text(formatDay(day), style: theme.textTheme.labelLarge),
              ),
              AppCard(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Column(
                  children: [
                    for (final h in habits)
                      if (h.countOn(day) > 0)
                        ListTile(
                          dense: true,
                          leading: Icon(h.icon, color: h.color),
                          title: Text(h.name),
                          trailing: h.isDoneOn(day)
                              ? Icon(Icons.check_circle, color: h.color)
                              : Text('${h.countOn(day)}/${h.target}'),
                        ),
                  ],
                ),
              ),
            ],
        ],
      ),
    );
  }
}
