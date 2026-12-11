import 'package:material_ui/material_ui.dart';

import '../core/dates.dart';
import '../features/challenges/models/challenge.dart';
import '../features/habits/models/habit.dart';
import 'app_store.dart';

class PlannedReminder {
  const PlannedReminder(this.id, this.at, this.title, this.body);
  final int id;
  final DateTime at;
  final String title;
  final String body;
}

/// How many days of reminders to schedule ahead. The plan is rebuilt every
/// time the data changes, so today's messages always reflect what's left.
const _daysAhead = 5;

/// iOS keeps at most 64 pending notifications per app.
const _maxReminders = 60;

/// Works out every reminder to schedule from [now] on:
/// - a morning plan for the day (with challenge progress),
/// - each habit's own reminder time, skipped once it's done today,
/// - an evening nudge about whatever is still open, and
/// - a "come back" nudge after the last planned day, in case the app isn't
///   opened (opening it pushes this further out).
List<PlannedReminder> planReminders(AppStore store, DateTime now) {
  final settings = store.settings;
  final plan = <PlannedReminder>[];
  if (!settings.reminders || store.habits.isEmpty) return plan;
  final today = dateOnly(now);

  for (var d = 0; d < _daysAhead; d++) {
    final day = addDays(today, d);
    DateTime at(TimeOfDay t) =>
        DateTime(day.year, day.month, day.day, t.hour, t.minute);
    void add(int slot, DateTime when, String title, String body) {
      if (when.isAfter(now)) {
        plan.add(PlannedReminder(d * 100 + slot, when, title, body));
      }
    }

    final open = d == 0
        ? store.habits.where((h) => !h.isDoneOn(day)).toList()
        : store.habits;
    if (open.isEmpty) continue;

    add(
      0,
      at(settings.morning),
      'Good morning ☀️',
      _challengeLine(store, day) ??
          '${_count(open.length)} on deck today: ${_names(open)}.',
    );

    for (final (i, habit) in store.habits.indexed) {
      final time = habit.reminder;
      if (time == null || !open.contains(habit) || i > 80) continue;
      add(
        10 + i,
        at(time),
        'Time for ${habit.name}',
        habit.kind == HabitKind.count
            ? 'You planned ${habit.target}× today. Ready for the next one?'
            : 'You set this intention for today. Ready when you are.',
      );
    }

    if (d == 0) {
      final top = open.reduce(
        (a, b) => a.currentStreak >= b.currentStreak ? a : b,
      );
      add(
        1,
        at(settings.evening),
        "Don't forget: ${_names(open)}",
        top.currentStreak > 0
            ? 'Your ${top.currentStreak}-day ${top.name} streak is on the line 🔥'
            : 'A quick check-in before bed keeps the momentum going.',
      );
    } else {
      add(
        1,
        at(settings.evening),
        'How did today go?',
        'Check in before bed to keep your streaks alive 🔥',
      );
    }
  }

  final comebackDay = addDays(today, _daysAhead);
  plan.add(
    PlannedReminder(
      900,
      DateTime(
        comebackDay.year,
        comebackDay.month,
        comebackDay.day,
        settings.evening.hour,
        settings.evening.minute,
      ),
      'Your habits miss you 🌱',
      'Jump back in. One check-in is all it takes to restart.',
    ),
  );

  plan.sort((a, b) => a.at.compareTo(b.at));
  return plan.take(_maxReminders).toList();
}

/// "Day 2 of your 3-day Workout challenge. Keep it going! 💪"
String? _challengeLine(AppStore store, DateTime day) {
  for (final (challenge, habit) in store.openChallenges) {
    if (challenge.status(habit) != ChallengeStatus.active) continue;
    if (day.isBefore(challenge.startDate) || day.isAfter(challenge.endDate)) {
      continue;
    }
    final n = challenge.dayNumber(day);
    return n == challenge.days
        ? 'Final day of your ${challenge.days}-day ${habit.name} challenge. Finish strong! 🏆'
        : 'Day $n of your ${challenge.days}-day ${habit.name} challenge. Keep it going! 💪';
  }
  return null;
}

String _count(int n) => n == 1 ? '1 habit' : '$n habits';

/// "Read", "Read and Workout", or "Read, Workout and 2 more".
String _names(List<Habit> habits) {
  final names = habits.map((h) => h.name).toList();
  if (names.length == 1) return names.first;
  if (names.length == 2) return '${names[0]} and ${names[1]}';
  return '${names[0]}, ${names[1]} and ${names.length - 2} more';
}
