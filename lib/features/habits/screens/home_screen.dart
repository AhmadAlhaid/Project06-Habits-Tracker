import 'package:material_ui/material_ui.dart';

import '../../../app/app_store.dart';
import '../../../core/dates.dart';
import '../../../layout/layout.dart';
import '../../challenges/models/challenge.dart';
import '../../challenges/widgets/challenge_banner.dart';
import '../../settings/screens/settings_screen.dart';
import '../models/habit.dart';
import '../widgets/add_habit_sheet.dart';
import '../widgets/check_in_rewards.dart';
import '../widgets/habit_card.dart';
import 'habit_detail_screen.dart';

/// Today: check in on habits. This is the core loop's home.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Future<void> _addHabit(BuildContext context) async {
    final store = AppScope.read(context);
    final habit = await showHabitSheet(context);
    if (habit != null) store.addHabit(habit);
  }

  void _deleteHabit(BuildContext context, Habit habit) {
    final store = AppScope.read(context);
    final deleted = store.deleteHabit(habit);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Deleted "${habit.name}"'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => store.restoreHabit(deleted),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final habits = store.habits;
    final open = store.openChallenges;

    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        title: Column(
          crossAxisAlignment: .start,
          children: [
            const Text('Today'),
            Text(
              _longDate(DateTime.now()),
              style: Theme.of(context).textTheme.labelMedium,
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
          ),
        ],
      ),
      body: habits.isEmpty
          ? EmptyState(
              icon: Icons.eco,
              title: 'No habits yet',
              message: 'Start small. Add one habit you want to build.',
              action: PrimaryButton(
                label: 'Add your first habit',
                icon: Icons.add,
                onPressed: () => _addHabit(context),
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
              children: [
                _ProgressHeader(
                  done: store.doneTodayCount,
                  total: habits.length,
                ),
                const SizedBox(height: 12),
                for (final (challenge, habit) in open) ...[
                  ChallengeBanner(challenge: challenge, habit: habit),
                  const SizedBox(height: 12),
                ],
                if (open.isEmpty) ...[
                  const StartChallengeCard(),
                  const SizedBox(height: 12),
                ],
                for (final habit in habits)
                  Padding(
                    key: ValueKey(habit.id),
                    padding: const EdgeInsets.only(bottom: 12),
                    child: SwipeToDelete(
                      itemKey: ValueKey('dismiss-${habit.id}'),
                      onDelete: () => _deleteHabit(context, habit),
                      child: HabitCard(
                        habit: habit,
                        challengeLabel: _challengeLabel(store, habit),
                        onCheckIn: (origin) =>
                            checkInHabit(context, habit, origin: origin),
                        onUndo: () => store.undoCheckIn(habit, DateTime.now()),
                        onToggleDay: (day) =>
                            toggleHabitDay(context, habit, day),
                        onOpen: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                HabitDetailScreen(habitId: habit.id),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addHabit(context),
        icon: const Icon(Icons.add),
        label: const Text('New habit'),
      ),
    );
  }

  String? _challengeLabel(AppStore store, Habit habit) {
    final c = store.currentChallengeFor(habit);
    if (c == null || c.status(habit) != ChallengeStatus.active) return null;
    return 'Day ${c.dayNumber(currentDay())}/${c.days}';
  }

  static const _weekdays = [
    'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', //
    'Sunday',
  ];
  static const _months = [
    'January', 'February', 'March', 'April', 'May', 'June', 'July', //
    'August', 'September', 'October', 'November', 'December',
  ];

  static String _longDate(DateTime d) =>
      '${_weekdays[d.weekday - 1]}, ${_months[d.month - 1]} ${d.day}';
}

class _ProgressHeader extends StatelessWidget {
  const _ProgressHeader({required this.done, required this.total});

  final int done;
  final int total;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final allDone = total > 0 && done == total;
    final progress = total == 0 ? 0.0 : done / total;
    final message = allDone
        ? 'All done for today! 🎉'
        : '${total - done} habit${total - done == 1 ? '' : 's'} left today';
    final background = allDone
        ? theme.colorScheme.tertiaryContainer
        : theme.colorScheme.primaryContainer;
    final foreground = allDone
        ? theme.colorScheme.onTertiaryContainer
        : theme.colorScheme.onPrimaryContainer;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(24),
      ),
      child: AppCard(
        color: Colors.transparent,
        padding: const EdgeInsets.all(20),
        radius: 24,
        child: Row(
          children: [
            ProgressRing(
              value: progress,
              color: allDone ? theme.colorScheme.tertiary : null,
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: .start,
                children: [
                  Text(
                    '$done of $total completed',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: foreground,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    child: Text(
                      message,
                      key: ValueKey(message),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: foreground,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
