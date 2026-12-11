import '../../../core/dates.dart';
import '../../habits/models/habit.dart';

enum ChallengeStatus { active, completed, failed }

/// Challenge lengths, in order. Finishing one offers the next.
const challengeLadder = [3, 7, 14, 30];

/// The next step up the ladder after finishing a [days]-day challenge.
int nextChallengeLength(int days) =>
    challengeLadder.firstWhere((d) => d > days, orElse: () => days);

/// "Complete [habitId] every day for [days] days, starting [startDate]."
class Challenge {
  Challenge({
    required this.id,
    required this.habitId,
    required this.days,
    required DateTime startDate,
    this.celebrated = false,
  }) : startDate = dateOnly(startDate);

  final String id;
  final String habitId;
  final int days;
  final DateTime startDate;

  /// Whether the completion reward was already shown, so it fires only once.
  bool celebrated;

  DateTime get endDate => addDays(startDate, days - 1);

  /// Which day of the challenge [day] is, from 1 to [days].
  int dayNumber(DateTime day) =>
      (daysBetween(startDate, day) + 1).clamp(1, days);

  int daysDone(Habit habit) =>
      [for (var i = 0; i < days; i++) addDays(startDate, i)]
          .where(habit.isDoneOn)
          .length;

  ChallengeStatus status(Habit habit) {
    if (daysDone(habit) == days) return ChallengeStatus.completed;
    final today = currentDay();
    for (var i = 0; i < days; i++) {
      final day = addDays(startDate, i);
      if (day.isBefore(today) && !habit.isDoneOn(day)) {
        return ChallengeStatus.failed;
      }
    }
    return ChallengeStatus.active;
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'habitId': habitId,
    'days': days,
    'startDate': startDate.toIso8601String(),
    'celebrated': celebrated,
  };

  factory Challenge.fromJson(Map<String, Object?> json) => Challenge(
    id: json['id'] as String,
    habitId: json['habitId'] as String,
    days: json['days'] as int,
    startDate: DateTime.parse(json['startDate'] as String),
    celebrated: json['celebrated'] as bool? ?? false,
  );
}
