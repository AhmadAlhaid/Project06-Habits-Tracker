import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/dates.dart';
import '../features/challenges/models/challenge.dart';
import '../features/habits/models/habit.dart';
import '../features/settings/models/app_settings.dart';

/// What a check-in achieved, so the UI can pick how big a reward to show.
class CheckInResult {
  const CheckInResult({
    this.changed = false,
    this.completedHabit = false,
    this.completedDay = false,
    this.challenge,
    this.streak = 0,
  });

  static const none = CheckInResult();

  /// A check-in was actually recorded.
  final bool changed;

  /// This check-in met the habit's target for the day.
  final bool completedHabit;

  /// This check-in finished the last open habit of today.
  final bool completedDay;

  /// A challenge this check-in just finished, if any.
  final Challenge? challenge;
  final int streak;
}

/// All app state: habits, challenges and settings. Every change is saved to
/// [SharedPreferences] and announced to listeners.
class AppStore extends ChangeNotifier {
  AppStore({
    List<Habit>? habits,
    List<Challenge>? challenges,
    this.settings = const AppSettings(),
    this.onboarded = false,
    this._prefs,
  }) : habits = habits ?? [],
       challenges = challenges ?? [];

  static const _storageKey = 'app_state_v1';

  static Future<AppStore> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw == null) return AppStore(prefs: prefs);
    try {
      final json = jsonDecode(raw) as Map<String, Object?>;
      return AppStore(
        prefs: prefs,
        onboarded: json['onboarded'] as bool? ?? false,
        settings: AppSettings.fromJson(
          json['settings'] as Map<String, Object?>? ?? const {},
        ),
        habits: [
          for (final h in json['habits'] as List? ?? const [])
            Habit.fromJson(h as Map<String, Object?>),
        ],
        challenges: [
          for (final c in json['challenges'] as List? ?? const [])
            Challenge.fromJson(c as Map<String, Object?>),
        ],
      );
    } catch (e) {
      debugPrint('Could not read saved data, starting fresh: $e');
      return AppStore(prefs: prefs);
    }
  }

  final SharedPreferences? _prefs;
  final List<Habit> habits;
  final List<Challenge> challenges;
  AppSettings settings;
  bool onboarded;

  String newId() => DateTime.now().microsecondsSinceEpoch.toString();

  Habit? habitById(String id) {
    for (final h in habits) {
      if (h.id == id) return h;
    }
    return null;
  }

  int get doneTodayCount =>
      habits.where((h) => h.isDoneOn(DateTime.now())).length;

  bool get allDoneToday => habits.isNotEmpty && doneTodayCount == habits.length;

  // ---- Habits ----

  void addHabit(Habit habit) {
    habits.add(habit);
    _commit();
  }

  /// Swaps in an edited copy of a habit (same id).
  void replaceHabit(Habit updated) {
    final i = habits.indexWhere((h) => h.id == updated.id);
    if (i < 0) return;
    habits[i] = updated;
    _commit();
  }

  /// Removes a habit and its challenges. Pass the result to [restoreHabit]
  /// to undo.
  DeletedHabit deleteHabit(Habit habit) {
    final index = habits.indexOf(habit);
    final removed = challenges.where((c) => c.habitId == habit.id).toList();
    habits.remove(habit);
    challenges.removeWhere((c) => c.habitId == habit.id);
    _commit();
    return DeletedHabit(index, habit, removed);
  }

  void restoreHabit(DeletedHabit deleted) {
    habits.insert(deleted.index.clamp(0, habits.length), deleted.habit);
    challenges.addAll(deleted.challenges);
    _commit();
  }

  // ---- Check-ins ----

  /// One check-in for today: the core loop.
  CheckInResult checkIn(Habit habit) {
    final now = DateTime.now();
    final wasAllDone = allDoneToday;
    if (!habit.checkIn(now)) return CheckInResult.none;
    final completed = habit.isDoneOn(now);
    final result = CheckInResult(
      changed: true,
      completedHabit: completed,
      completedDay: completed && !wasAllDone && allDoneToday,
      challenge: completed ? _claimFinishedChallenge(habit) : null,
      streak: habit.currentStreak,
    );
    _commit();
    return result;
  }

  void undoCheckIn(Habit habit, DateTime day) {
    if (habit.undoCheckIn(day)) _commit();
  }

  /// Marks a whole day done or not done (the 7-day dots).
  CheckInResult setDayDone(Habit habit, DateTime day, bool done) {
    final wasAllDone = allDoneToday;
    habit.setDone(day, done);
    final isToday = dateOnly(day) == currentDay();
    final result = done
        ? CheckInResult(
            changed: true,
            completedHabit: true,
            completedDay: isToday && !wasAllDone && allDoneToday,
            challenge: _claimFinishedChallenge(habit),
            streak: habit.currentStreak,
          )
        : CheckInResult.none;
    _commit();
    return result;
  }

  // ---- Challenges ----

  /// The habit's challenge in progress (or just failed), if any. Finished
  /// challenges become trophies instead.
  Challenge? currentChallengeFor(Habit habit) {
    for (final c in challenges.reversed) {
      if (c.habitId == habit.id &&
          c.status(habit) != ChallengeStatus.completed) {
        return c;
      }
    }
    return null;
  }

  /// Challenges in progress or failed, paired with their habit.
  List<(Challenge, Habit)> get openChallenges => [
    for (final h in habits)
      if (currentChallengeFor(h) case final c?) (c, h),
  ];

  /// Finished challenges, newest first.
  List<(Challenge, Habit)> get trophies => [
    for (final c in challenges.reversed)
      if (habitById(c.habitId) case final h?)
        if (c.status(h) == ChallengeStatus.completed) (c, h),
  ];

  /// The length to offer for this habit's next challenge.
  int nextChallengeDaysFor(Habit habit) {
    var best = 0;
    for (final c in challenges) {
      if (c.habitId == habit.id &&
          c.days > best &&
          c.status(habit) == ChallengeStatus.completed) {
        best = c.days;
      }
    }
    return best == 0 ? challengeLadder.first : nextChallengeLength(best);
  }

  /// Starts a challenge today, replacing any unfinished one for the habit.
  Challenge startChallenge(Habit habit, int days) {
    challenges.removeWhere(
      (c) =>
          c.habitId == habit.id && c.status(habit) != ChallengeStatus.completed,
    );
    final challenge = Challenge(
      id: newId(),
      habitId: habit.id,
      days: days,
      startDate: DateTime.now(),
    );
    challenges.add(challenge);
    _commit();
    return challenge;
  }

  void dismissChallenge(Challenge challenge) {
    challenges.remove(challenge);
    _commit();
  }

  /// A challenge for [habit] that is now complete and hasn't been celebrated.
  /// Marks it celebrated so the reward fires once.
  Challenge? _claimFinishedChallenge(Habit habit) {
    for (final c in challenges) {
      if (c.habitId == habit.id &&
          !c.celebrated &&
          c.status(habit) == ChallengeStatus.completed) {
        c.celebrated = true;
        return c;
      }
    }
    return null;
  }

  // ---- App ----

  void updateSettings(AppSettings value) {
    settings = value;
    _commit();
  }

  void completeOnboarding({required Habit firstHabit, int? challengeDays}) {
    habits.add(firstHabit);
    if (challengeDays != null) {
      challenges.add(
        Challenge(
          id: newId(),
          habitId: firstHabit.id,
          days: challengeDays,
          startDate: DateTime.now(),
        ),
      );
    }
    onboarded = true;
    _commit();
  }

  void loadSampleData() {
    final existing = {for (final h in habits) h.id};
    habits.addAll(demoHabits().where((h) => !existing.contains(h.id)));
    onboarded = true;
    _commit();
  }

  void resetAll() {
    habits.clear();
    challenges.clear();
    settings = const AppSettings();
    onboarded = false;
    _commit();
  }

  /// Redraw everything, e.g. when the app comes back after midnight.
  void refresh() => notifyListeners();

  void _commit() {
    notifyListeners();
    _prefs?.setString(
      _storageKey,
      jsonEncode({
        'onboarded': onboarded,
        'settings': settings.toJson(),
        'habits': [for (final h in habits) h.toJson()],
        'challenges': [for (final c in challenges) c.toJson()],
      }),
    );
  }
}

class DeletedHabit {
  const DeletedHabit(this.index, this.habit, this.challenges);
  final int index;
  final Habit habit;
  final List<Challenge> challenges;
}

/// Makes the [AppStore] available below it and rebuilds dependents when it
/// changes.
class AppScope extends InheritedNotifier<AppStore> {
  const AppScope({super.key, required AppStore store, required super.child})
    : super(notifier: store);

  /// The store, rebuilding [context] when it changes.
  static AppStore of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;

  /// The store, without listening (for callbacks).
  static AppStore read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
