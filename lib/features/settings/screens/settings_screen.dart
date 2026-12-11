import 'package:material_ui/material_ui.dart';

import '../../../app/app_store.dart';
import '../../../app/reminders.dart';
import '../../../core/dates.dart';
import '../../../core/reward_feedback.dart';
import '../models/app_settings.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _pickTime(
    BuildContext context,
    TimeOfDay current,
    void Function(TimeOfDay) onPicked,
  ) async {
    final picked = await showTimePicker(context: context, initialTime: current);
    if (picked != null) onPicked(picked);
  }

  Future<void> _toggleReminders(BuildContext context, bool on) async {
    final store = AppScope.read(context);
    if (on && Reminders.supported) {
      final granted = await Reminders.requestPermission();
      if (!granted && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Notifications are blocked. Allow them in system settings.',
            ),
          ),
        );
      }
    }
    store.updateSettings(store.settings.copyWith(reminders: on));
  }

  Future<void> _reset(BuildContext context) async {
    final store = AppScope.read(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset everything?'),
        content: const Text(
          'All habits, history and trophies will be deleted. This cannot be '
          'undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    Navigator.popUntil(context, (route) => route.isFirst);
    store.resetAll();
  }

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final s = store.settings;
    void update(AppSettings Function(AppSettings) change) =>
        store.updateSettings(change(store.settings));

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          const _Header('Rewards'),
          SwitchListTile(
            secondary: const Icon(Icons.music_note_outlined),
            title: const Text('Sounds'),
            subtitle: const Text('A chime when you check in'),
            value: s.sound,
            onChanged: (v) {
              update((s) => s.copyWith(sound: v));
              if (v) {
                RewardFeedback.play(
                  RewardLevel.medium,
                  sound: true,
                  haptics: false,
                );
              }
            },
          ),
          SwitchListTile(
            secondary: const Icon(Icons.vibration),
            title: const Text('Haptics'),
            subtitle: const Text('A tap you can feel on each check-in'),
            value: s.haptics,
            onChanged: (v) {
              update((s) => s.copyWith(haptics: v));
              if (v) {
                RewardFeedback.play(
                  RewardLevel.medium,
                  sound: false,
                  haptics: true,
                );
              }
            },
          ),
          const _Header('Reminders'),
          SwitchListTile(
            secondary: const Icon(Icons.notifications_outlined),
            title: const Text('Daily check-ins'),
            subtitle: Text(
              Reminders.supported
                  ? 'Morning plan, evening nudge and habit reminders'
                  : 'Available in the phone app',
            ),
            value: s.reminders,
            onChanged: (v) => _toggleReminders(context, v),
          ),
          ListTile(
            enabled: s.reminders,
            leading: const Icon(Icons.wb_sunny_outlined),
            title: const Text('Morning plan'),
            trailing: Text(formatTimeOfDay(s.morning)),
            onTap: () => _pickTime(
              context,
              s.morning,
              (t) => update((s) => s.copyWith(morning: t)),
            ),
          ),
          ListTile(
            enabled: s.reminders,
            leading: const Icon(Icons.nightlight_outlined),
            title: const Text('Evening nudge'),
            subtitle: const Text("Only if something's left to do"),
            trailing: Text(formatTimeOfDay(s.evening)),
            onTap: () => _pickTime(
              context,
              s.evening,
              (t) => update((s) => s.copyWith(evening: t)),
            ),
          ),
          if (Reminders.supported)
            ListTile(
              enabled: s.reminders,
              leading: const Icon(Icons.send_outlined),
              title: const Text('Send a test reminder'),
              onTap: () async {
                await Reminders.requestPermission();
                await Reminders.showTest();
              },
            ),
          const _Header('Data'),
          ListTile(
            leading: const Icon(Icons.auto_awesome_outlined),
            title: const Text('Add sample habits'),
            subtitle: const Text('Four habits with a few weeks of history'),
            onTap: () {
              store.loadSampleData();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Sample habits added')),
              );
            },
          ),
          ListTile(
            leading: Icon(
              Icons.restart_alt,
              color: Theme.of(context).colorScheme.error,
            ),
            title: const Text('Reset everything'),
            onTap: () => _reset(context),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
      child: Text(
        title,
        style: theme.textTheme.labelLarge?.copyWith(
          color: theme.colorScheme.primary,
        ),
      ),
    );
  }
}
