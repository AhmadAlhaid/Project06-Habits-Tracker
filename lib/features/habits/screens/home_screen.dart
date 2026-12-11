import 'package:material_ui/material_ui.dart';

import '../../../layout/layout.dart';
import '../models/habit.dart';
import '../widgets/add_habit_sheet.dart';
import '../widgets/habit_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // In-memory only: data resets when the app restarts (demo app).
  final List<Habit> _habits = demoHabits();

  Future<void> _addHabit() async {
    final habit = await showAddHabitSheet(context);
    if (habit != null) setState(() => _habits.add(habit));
  }

  void _deleteHabit(int index) {
    final removed = _habits.removeAt(index);
    setState(() {});
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Deleted "${removed.name}"'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => setState(() => _habits.insert(index, removed)),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final doneToday = _habits.where((h) => h.isDoneOn(DateTime.now())).length;

    return Scaffold(
      appBar: AppBar(title: const Text('My Habits'), centerTitle: false),
      body: _habits.isEmpty
          ? EmptyState(
              icon: Icons.eco,
              title: 'No habits yet',
              message: 'Start small. Add one habit you want to build.',
              action: PrimaryButton(
                label: 'Add your first habit',
                icon: Icons.add,
                onPressed: _addHabit,
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
              children: [
                _ProgressHeader(done: doneToday, total: _habits.length),
                const SizedBox(height: 16),
                for (var i = 0; i < _habits.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: SwipeToDelete(
                      itemKey: ValueKey(_habits[i].id),
                      onDelete: () => _deleteHabit(i),
                      child: HabitCard(
                        habit: _habits[i],
                        onToggle: (day) =>
                            setState(() => _habits[i].toggle(day)),
                      ),
                    ),
                  ),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addHabit,
        icon: const Icon(Icons.add),
        label: const Text('New habit'),
      ),
    );
  }
}

class _ProgressHeader extends StatelessWidget {
  const _ProgressHeader({required this.done, required this.total});

  final int done;
  final int total;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final progress = total == 0 ? 0.0 : done / total;
    final message = done == total
        ? 'All done for today! 🎉'
        : '${total - done} habit${total - done == 1 ? '' : 's'} left today';

    return AppCard(
      color: theme.colorScheme.primaryContainer,
      padding: const EdgeInsets.all(20),
      radius: 24,
      child: Row(
        children: [
          ProgressRing(value: progress),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: .start,
              children: [
                Text(
                  '$done of $total completed',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: theme.colorScheme.onPrimaryContainer,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  message,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
