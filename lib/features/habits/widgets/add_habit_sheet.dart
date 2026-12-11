import 'package:material_ui/material_ui.dart';

import '../../../core/dates.dart';
import '../../../layout/layout.dart';
import '../models/habit.dart';

/// Shows a bottom sheet for creating a habit, or editing [existing].
/// Returns the new or updated habit, or null if cancelled.
Future<Habit?> showHabitSheet(BuildContext context, {Habit? existing}) {
  return showModalBottomSheet<Habit>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _HabitSheet(existing: existing),
  );
}

class _HabitSheet extends StatefulWidget {
  const _HabitSheet({this.existing});

  final Habit? existing;

  @override
  State<_HabitSheet> createState() => _HabitSheetState();
}

class _HabitSheetState extends State<_HabitSheet> {
  late final _controller = TextEditingController(text: widget.existing?.name);
  late String _iconKey = widget.existing?.iconKey ?? habitIcons.keys.first;
  late Color _color = widget.existing?.color ?? habitColors.first;
  late HabitKind _kind = widget.existing?.kind ?? HabitKind.daily;
  late int _target = widget.existing?.kind == HabitKind.count
      ? widget.existing!.target
      : 3;
  late TimeOfDay? _reminder = widget.existing?.reminder;

  bool get _editing => widget.existing != null;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _controller.text.trim();
    if (name.isEmpty) return;
    final existing = widget.existing;
    Navigator.pop(
      context,
      existing != null
          ? existing.copyWith(
              name: name,
              iconKey: _iconKey,
              color: _color,
              kind: _kind,
              target: _target,
              reminder: () => _reminder,
            )
          : Habit(
              id: DateTime.now().microsecondsSinceEpoch.toString(),
              name: name,
              iconKey: _iconKey,
              color: _color,
              kind: _kind,
              target: _target,
              reminder: _reminder,
            ),
    );
  }

  Future<void> _pickReminder() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _reminder ?? const TimeOfDay(hour: 9, minute: 0),
    );
    if (picked != null) setState(() => _reminder = picked);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final reminder = _reminder;
    return Padding(
      // Lift the sheet above the on-screen keyboard.
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: .min,
          crossAxisAlignment: .stretch,
          children: [
            Text(
              _editing ? 'Edit habit' : 'New habit',
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _controller,
              autofocus: !_editing,
              textCapitalization: .sentences,
              decoration: const InputDecoration(
                labelText: 'Name',
                hintText: 'e.g. Walk 10,000 steps',
                border: OutlineInputBorder(),
              ),
              onChanged: (_) => setState(() {}),
              onSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: 20),
            Text('How often', style: theme.textTheme.labelLarge),
            const SizedBox(height: 8),
            SegmentedButton<HabitKind>(
              segments: const [
                ButtonSegment(
                  value: HabitKind.daily,
                  label: Text('Once a day'),
                  icon: Icon(Icons.check_circle_outline),
                ),
                ButtonSegment(
                  value: HabitKind.count,
                  label: Text('Several times'),
                  icon: Icon(Icons.repeat),
                ),
              ],
              selected: {_kind},
              onSelectionChanged: (s) => setState(() => _kind = s.first),
            ),
            if (_kind == HabitKind.count) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  const Expanded(child: Text('Times per day')),
                  IconButton.filledTonal(
                    tooltip: 'Fewer',
                    onPressed: _target > 2
                        ? () => setState(() => _target--)
                        : null,
                    icon: const Icon(Icons.remove),
                  ),
                  SizedBox(
                    width: 44,
                    child: Text(
                      '$_target',
                      textAlign: .center,
                      style: theme.textTheme.titleLarge,
                    ),
                  ),
                  IconButton.filledTonal(
                    tooltip: 'More',
                    onPressed: _target < 20
                        ? () => setState(() => _target++)
                        : null,
                    icon: const Icon(Icons.add),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 20),
            Text('Icon', style: theme.textTheme.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final MapEntry(:key, :value) in habitIcons.entries)
                  ChoiceChip(
                    label: Icon(value, size: 20),
                    selected: key == _iconKey,
                    showCheckmark: false,
                    onSelected: (_) => setState(() => _iconKey = key),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            Text('Color', style: theme.textTheme.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final color in habitColors)
                  GestureDetector(
                    onTap: () => setState(() => _color = color),
                    child: CircleAvatar(
                      radius: 18,
                      backgroundColor: color,
                      child: color.toARGB32() == _color.toARGB32()
                          ? const Icon(
                              Icons.check,
                              color: Colors.white,
                              size: 20,
                            )
                          : null,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.notifications_active_outlined),
              title: const Text('Daily reminder'),
              subtitle: Text(
                reminder == null ? 'Off' : formatTimeOfDay(reminder),
              ),
              onTap: _pickReminder,
              trailing: reminder == null
                  ? const Icon(Icons.chevron_right)
                  : IconButton(
                      tooltip: 'Turn off reminder',
                      onPressed: () => setState(() => _reminder = null),
                      icon: const Icon(Icons.close),
                    ),
            ),
            const SizedBox(height: 12),
            PrimaryButton(
              label: _editing ? 'Save' : 'Add habit',
              onPressed: _controller.text.trim().isEmpty ? null : _submit,
            ),
          ],
        ),
      ),
    );
  }
}
