import 'package:material_ui/material_ui.dart';

import '../../../app/app_store.dart';
import '../../../core/dates.dart';
import '../../../layout/layout.dart';
import '../../habits/models/habit.dart';
import '../models/challenge.dart';

/// Shows one running (or just failed) challenge with its day-by-day progress.
class ChallengeBanner extends StatelessWidget {
  const ChallengeBanner({
    super.key,
    required this.challenge,
    required this.habit,
  });

  final Challenge challenge;
  final Habit habit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final store = AppScope.read(context);
    final failed = challenge.status(habit) == ChallengeStatus.failed;
    final day = challenge.dayNumber(currentDay());
    final done = challenge.daysDone(habit);
    final onColor = theme.colorScheme.onTertiaryContainer;

    return AppCard(
      color: theme.colorScheme.tertiaryContainer,
      child: Column(
        crossAxisAlignment: .start,
        children: [
          Row(
            children: [
              Icon(failed ? Icons.replay : Icons.emoji_events, color: onColor),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  '${challenge.days}-day ${habit.name} challenge',
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: onColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              if (!failed)
                Text(
                  'Day $day of ${challenge.days}',
                  style: theme.textTheme.labelMedium?.copyWith(color: onColor),
                ),
            ],
          ),
          const SizedBox(height: 12),
          SegmentedProgress(
            total: challenge.days,
            filled: done,
            color: failed ? theme.colorScheme.outline : onColor,
          ),
          const SizedBox(height: 10),
          if (failed)
            Row(
              children: [
                Expanded(
                  child: Text(
                    'You missed a day. Every streak starts with day one.',
                    style: theme.textTheme.bodySmall?.copyWith(color: onColor),
                  ),
                ),
                TextButton(
                  onPressed: () => store.dismissChallenge(challenge),
                  child: const Text('Dismiss'),
                ),
                FilledButton.tonal(
                  onPressed: () => store.startChallenge(habit, challenge.days),
                  child: const Text('Restart'),
                ),
              ],
            )
          else
            Text(
              habit.isDoneOn(DateTime.now())
                  ? (done == challenge.days - 1
                        ? 'Done for today. One more day to the trophy!'
                        : "Done for today. See you tomorrow!")
                  : 'Check in on ${habit.name} today to stay on track.',
              style: theme.textTheme.bodySmall?.copyWith(color: onColor),
            ),
        ],
      ),
    );
  }
}

/// A prompt to start a challenge, for when none is running.
class StartChallengeCard extends StatelessWidget {
  const StartChallengeCard({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      onTap: () => pickChallenge(context),
      color: theme.colorScheme.secondaryContainer,
      child: Row(
        children: [
          Icon(Icons.flag, color: theme.colorScheme.onSecondaryContainer),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: .start,
              children: [
                Text(
                  'Take on a challenge',
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: theme.colorScheme.onSecondaryContainer,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Do one habit every day in a row and earn a trophy.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSecondaryContainer,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            Icons.chevron_right,
            color: theme.colorScheme.onSecondaryContainer,
          ),
        ],
      ),
    );
  }
}

/// Lets the user pick a habit (if [habit] isn't given) and starts its next
/// challenge.
Future<void> pickChallenge(BuildContext context, {Habit? habit}) async {
  final store = AppScope.read(context);
  final chosen =
      habit ??
      await showModalBottomSheet<Habit>(
        context: context,
        showDragHandle: true,
        builder: (context) => SafeArea(
          child: Column(
            mainAxisSize: .min,
            crossAxisAlignment: .stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: Text(
                  'Pick a habit to challenge',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    for (final h in store.habits)
                      ListTile(
                        leading: Icon(h.icon, color: h.color),
                        title: Text(h.name),
                        subtitle: Text(
                          '${store.nextChallengeDaysFor(h)} days in a row',
                        ),
                        onTap: () => Navigator.pop(context, h),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
  if (chosen == null) return;
  final days = store.nextChallengeDaysFor(chosen);
  store.startChallenge(chosen, days);
  if (context.mounted) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'Challenge on! $days days of ${chosen.name}. Day 1 is today.',
          ),
        ),
      );
  }
}
