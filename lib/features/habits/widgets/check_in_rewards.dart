import 'package:material_ui/material_ui.dart';

import '../../../app/app_store.dart';
import '../../../core/reward_feedback.dart';
import '../../../layout/layout.dart';
import '../../challenges/widgets/challenge_complete.dart';
import '../models/habit.dart';

/// Streak lengths that get an extra shout-out.
const _milestones = {3, 7, 14, 21, 30, 50, 100, 365};

/// The reward half of the core loop. Picks a reward that matches what the
/// check-in achieved, from a soft tick to a full-screen celebration:
///
/// | Moment              | Visual                     | Haptic       | Sound   |
/// |---------------------|----------------------------|--------------|---------|
/// | one of several      | button pops                | click        | soft    |
/// | habit done          | confetti from the button   | medium       | chime   |
/// | streak milestone    | + message                  | medium       | chime   |
/// | every habit done    | confetti shower + message  | double heavy | fanfare |
/// | challenge finished  | trophy screen              | double heavy | fanfare |
Future<void> rewardCheckIn(
  BuildContext context,
  Habit habit,
  CheckInResult result, {
  Offset? origin,
}) async {
  if (!result.changed) return;
  final store = AppScope.read(context);
  final settings = store.settings;
  void feedback(RewardLevel level) => RewardFeedback.play(
    level,
    sound: settings.sound,
    haptics: settings.haptics,
  );

  final challenge = result.challenge;
  if (challenge != null) {
    feedback(RewardLevel.big);
    await showChallengeComplete(context, challenge, habit);
    return;
  }

  if (result.completedDay) {
    feedback(RewardLevel.big);
    showConfetti(context, count: 70);
    _toast(context, 'Perfect day! Every habit done 🎉');
    return;
  }

  if (result.completedHabit) {
    feedback(RewardLevel.medium);
    showConfetti(
      context,
      origin: origin,
      colors: [habit.color, Colors.amber, Colors.white],
    );
    final streak = result.streak;
    if (_milestones.contains(streak)) {
      _toast(context, '🔥 $streak-day streak on ${habit.name}! Keep it up.');
    }
    return;
  }

  feedback(RewardLevel.small);
}

void _toast(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ),
    );
}

/// Checks in on [habit] for today, then shows the matching reward.
Future<void> checkInHabit(
  BuildContext context,
  Habit habit, {
  Offset? origin,
}) async {
  final result = AppScope.read(context).checkIn(habit);
  await rewardCheckIn(context, habit, result, origin: origin);
}

/// Flips a whole day between done and not done (the 7-day dots).
Future<void> toggleHabitDay(
  BuildContext context,
  Habit habit,
  DateTime day,
) async {
  final result = AppScope.read(context)
      .setDayDone(habit, day, !habit.isDoneOn(day));
  await rewardCheckIn(context, habit, result);
}
