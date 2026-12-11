import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:habits_tracker/app/app_store.dart';
import 'package:habits_tracker/app/reminder_plan.dart';
import 'package:habits_tracker/core/dates.dart';
import 'package:habits_tracker/features/challenges/models/challenge.dart';
import 'package:habits_tracker/features/habits/models/habit.dart';
import 'package:habits_tracker/features/settings/models/app_settings.dart';
import 'package:habits_tracker/main.dart';

/// A store with the sample habits, onboarding done, and no sound/haptics
/// (no audio plugin in tests). Nothing is saved to disk.
AppStore demoStore() => AppStore(
  habits: demoHabits(),
  onboarded: true,
  settings: const AppSettings(sound: false, haptics: false),
);

Habit dailyHabit({String id = 'h'}) => Habit(
  id: id,
  name: 'Workout',
  iconKey: 'fitness',
  color: Colors.red,
  createdAt: addDays(currentDay(), -10),
);

void main() {
  group('app', () {
    testWidgets('shows demo habits and adds a new one', (tester) async {
      await tester.pumpWidget(HabitsApp(store: demoStore()));

      expect(find.text('Today'), findsWidgets);
      expect(find.text('Workout'), findsOneWidget);

      await tester.tap(find.text('New habit'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'Stretch');
      await tester.pump();
      await tester.tap(find.text('Add habit'));
      await tester.pumpAndSettle();

      // The new habit may be below the fold.
      await tester.scrollUntilVisible(find.text('Stretch'), 200);
      expect(find.text('Stretch'), findsOneWidget);
    });

    testWidgets('checking in updates the progress header', (tester) async {
      await tester.pumpWidget(HabitsApp(store: demoStore()));

      // Demo data: only Workout is done today.
      expect(find.text('1 of 4 completed'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Mark done').first);
      await tester.pump();

      expect(find.text('2 of 4 completed'), findsOneWidget);
      await tester.pumpAndSettle(); // Let the confetti finish.
    });

    testWidgets('new users see onboarding', (tester) async {
      await tester.pumpWidget(HabitsApp(store: AppStore()));
      expect(find.text("Let's go"), findsOneWidget);
    });
  });

  group('Habit', () {
    test('count habits are done only at their target', () {
      final h = Habit(
        id: 'w',
        name: 'Water',
        iconKey: 'water',
        color: Colors.blue,
        kind: HabitKind.count,
        target: 3,
      );
      final now = DateTime.now();
      expect(h.checkIn(now), isTrue);
      expect(h.checkIn(now), isTrue);
      expect(h.isDoneOn(now), isFalse);
      expect(h.checkIn(now), isTrue);
      expect(h.isDoneOn(now), isTrue);
      expect(h.checkIn(now), isFalse, reason: 'capped at the target');
      h.undoCheckIn(now);
      expect(h.countOn(now), 2);
    });

    test('streaks survive until the day ends', () {
      final h = dailyHabit();
      final today = currentDay();
      h.setDone(addDays(today, -1), true);
      h.setDone(addDays(today, -2), true);
      expect(h.currentStreak, 2);
      h.setDone(today, true);
      expect(h.currentStreak, 3);
      expect(h.bestStreak, 3);
    });

    test('survives a save and load', () {
      final h = dailyHabit()..setDone(currentDay(), true);
      final copy = Habit.fromJson(h.toJson());
      expect(copy.isDoneOn(DateTime.now()), isTrue);
      expect(copy.name, h.name);
    });
  });

  group('challenges', () {
    test('finishing the last day completes the challenge once', () {
      final h = dailyHabit();
      final today = currentDay();
      h.setDone(addDays(today, -2), true);
      h.setDone(addDays(today, -1), true);
      final store = AppStore(
        habits: [h],
        challenges: [
          Challenge(
            id: 'c',
            habitId: h.id,
            days: 3,
            startDate: addDays(today, -2),
          ),
        ],
      );

      final result = store.checkIn(h);
      expect(result.challenge?.id, 'c');
      expect(store.trophies, hasLength(1));
      expect(store.nextChallengeDaysFor(h), 7);

      store.undoCheckIn(h, today);
      expect(store.checkIn(h).challenge, isNull, reason: 'rewarded once');
    });

    test('a missed day fails the challenge', () {
      final h = dailyHabit();
      final c = Challenge(
        id: 'c',
        habitId: h.id,
        days: 3,
        startDate: addDays(currentDay(), -1),
      );
      expect(c.status(h), ChallengeStatus.failed);
    });
  });

  group('reminders', () {
    test('skip habits already done today', () {
      final now = DateTime.now();
      final h = Habit(
        id: 'r',
        name: 'Read',
        iconKey: 'book',
        color: Colors.orange,
        reminder: TimeOfDay(hour: 23, minute: 59),
      )..setDone(now, true);
      final plan = planReminders(
        AppStore(habits: [h], onboarded: true),
        DateTime(now.year, now.month, now.day, 0, 1),
      );
      expect(plan.where((r) => dateOnly(r.at) == dateOnly(now)), isEmpty);
      expect(plan.any((r) => r.title == 'Time for Read'), isTrue);
    });
  });
}
