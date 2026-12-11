import 'package:material_ui/material_ui.dart';

import '../../../app/app_store.dart';
import '../../../layout/layout.dart';
import '../../habits/models/habit.dart';
import '../models/challenge.dart';

/// The trophy moment when a challenge is finished. Offers the next, longer
/// challenge right away, which keeps the loop going.
Future<void> showChallengeComplete(
  BuildContext context,
  Challenge challenge,
  Habit habit,
) async {
  final store = AppScope.read(context);
  final next = nextChallengeLength(challenge.days);
  final canLevelUp = next > challenge.days;
  final again = await showCelebration(
    context,
    icon: Icons.emoji_events,
    color: Colors.amber.shade700,
    title: '${challenge.days}-day challenge complete!',
    message: canLevelUp
        ? 'You did ${habit.name} ${challenge.days} days in a row. '
              "That's how habits are built. Ready for $next days?"
        : 'You did ${habit.name} ${challenge.days} days in a row. '
              'This one is part of you now.',
    primaryLabel: canLevelUp ? 'Start $next-day challenge' : 'Go again',
    secondaryLabel: 'Maybe later',
  );
  if (again == true) store.startChallenge(habit, next);
}
