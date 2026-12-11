import 'package:material_ui/material_ui.dart';

/// Strips the time part so dates can be compared/stored as calendar days.
DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    Set<DateTime>? completedDays,
  }) : completedDays = completedDays ?? {};

  final String id;
  final String name;
  final IconData icon;
  final Color color;

  /// Calendar days (time stripped) on which the habit was completed.
  final Set<DateTime> completedDays;

  bool isDoneOn(DateTime day) => completedDays.contains(dateOnly(day));

  void toggle(DateTime day) {
    final d = dateOnly(day);
    if (!completedDays.remove(d)) completedDays.add(d);
  }

  /// Consecutive completed days ending today (or yesterday, if today
  /// isn't checked yet — the streak is still "alive" until the day ends).
  int get currentStreak {
    var day = dateOnly(DateTime.now());
    if (!completedDays.contains(day)) {
      day = day.subtract(const Duration(days: 1));
    }
    var streak = 0;
    while (completedDays.contains(day)) {
      streak++;
      day = day.subtract(const Duration(days: 1));
    }
    return streak;
  }
}

/// Seed data so the demo looks alive on first launch.
List<Habit> demoHabits() {
  final today = dateOnly(DateTime.now());
  Set<DateTime> daysAgo(List<int> offsets) => {
    for (final o in offsets) today.subtract(Duration(days: o)),
  };

  return [
    Habit(
      id: 'water',
      name: 'Drink 8 glasses of water',
      icon: Icons.water_drop,
      color: Colors.blue,
      completedDays: daysAgo([0, 1, 2, 3, 4, 6]),
    ),
    Habit(
      id: 'read',
      name: 'Read 20 minutes',
      icon: Icons.menu_book,
      color: Colors.orange,
      completedDays: daysAgo([1, 2, 3, 5]),
    ),
    Habit(
      id: 'workout',
      name: 'Workout',
      icon: Icons.fitness_center,
      color: Colors.red,
      completedDays: daysAgo([0, 2, 4, 6]),
    ),
    Habit(
      id: 'meditate',
      name: 'Meditate',
      icon: Icons.self_improvement,
      color: Colors.teal,
      completedDays: daysAgo([1]),
    ),
  ];
}
