import 'package:material_ui/material_ui.dart';

import '../../../layout/layout.dart';
import '../models/habit.dart';

const _iconChoices = <IconData>[
  Icons.check_circle,
  Icons.water_drop,
  Icons.menu_book,
  Icons.fitness_center,
  Icons.self_improvement,
  Icons.directions_run,
  Icons.bedtime,
  Icons.restaurant,
  Icons.code,
  Icons.music_note,
];

const _colorChoices = <Color>[
  Colors.indigo,
  Colors.blue,
  Colors.teal,
  Colors.green,
  Colors.orange,
  Colors.red,
  Colors.pink,
  Colors.purple,
];

/// Shows a bottom sheet for creating a habit. Returns null if cancelled.
Future<Habit?> showAddHabitSheet(BuildContext context) {
  return showModalBottomSheet<Habit>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => const _AddHabitSheet(),
  );
}

class _AddHabitSheet extends StatefulWidget {
  const _AddHabitSheet();

  @override
  State<_AddHabitSheet> createState() => _AddHabitSheetState();
}

class _AddHabitSheetState extends State<_AddHabitSheet> {
  final _controller = TextEditingController();
  IconData _icon = _iconChoices.first;
  Color _color = _colorChoices.first;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _controller.text.trim();
    if (name.isEmpty) return;
    Navigator.pop(
      context,
      Habit(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        name: name,
        icon: _icon,
        color: _color,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      // Lift the sheet above the on-screen keyboard.
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        MediaQuery.viewInsetsOf(context).bottom + 20,
      ),
      child: Column(
        mainAxisSize: .min,
        crossAxisAlignment: .stretch,
        children: [
          Text('New habit', style: theme.textTheme.titleLarge),
          const SizedBox(height: 16),
          TextField(
            controller: _controller,
            autofocus: true,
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
          Text('Icon', style: theme.textTheme.labelLarge),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final icon in _iconChoices)
                ChoiceChip(
                  label: Icon(icon, size: 20),
                  selected: icon == _icon,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _icon = icon),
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
              for (final color in _colorChoices)
                GestureDetector(
                  onTap: () => setState(() => _color = color),
                  child: CircleAvatar(
                    radius: 18,
                    backgroundColor: color,
                    child: color == _color
                        ? const Icon(Icons.check, color: Colors.white, size: 20)
                        : null,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 24),
          PrimaryButton(
            label: 'Add habit',
            onPressed: _controller.text.trim().isEmpty ? null : _submit,
          ),
        ],
      ),
    );
  }
}
