import 'package:material_ui/material_ui.dart';

import '../../../app/app_store.dart';
import '../../../app/reminders.dart';
import '../../../layout/layout.dart';
import '../../challenges/models/challenge.dart';
import '../../habits/models/habit.dart';

/// A starter habit to pick from on the second page.
typedef _Starter = ({
  String name,
  String icon,
  Color color,
  HabitKind kind,
  int target,
});

const List<_Starter> _starters = [
  (
    name: 'Drink water',
    icon: 'water',
    color: Colors.blue,
    kind: HabitKind.count,
    target: 8,
  ),
  (
    name: 'Read 10 pages',
    icon: 'book',
    color: Colors.orange,
    kind: HabitKind.daily,
    target: 1,
  ),
  (
    name: 'Move for 20 minutes',
    icon: 'run',
    color: Colors.red,
    kind: HabitKind.daily,
    target: 1,
  ),
  (
    name: 'Meditate',
    icon: 'meditate',
    color: Colors.teal,
    kind: HabitKind.daily,
    target: 1,
  ),
  (
    name: 'In bed by 11 PM',
    icon: 'sleep',
    color: Colors.indigo,
    kind: HabitKind.daily,
    target: 1,
  ),
  (
    name: 'Take vitamins',
    icon: 'pill',
    color: Colors.green,
    kind: HabitKind.daily,
    target: 1,
  ),
];

/// First launch: welcome, pick a first habit, then start a 3-day challenge
/// and turn on reminders.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pages = PageController();
  final _custom = TextEditingController();
  int _page = 0;
  _Starter? _starter;
  bool _reminders = true;
  bool _starting = false;

  static final _challengeDays = challengeLadder.first;

  String get _habitName => _custom.text.trim().isNotEmpty
      ? _custom.text.trim()
      : _starter?.name ?? '';

  @override
  void dispose() {
    _pages.dispose();
    _custom.dispose();
    super.dispose();
  }

  void _goTo(int page) {
    FocusScope.of(context).unfocus();
    _pages.animateToPage(
      page,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _start() async {
    if (_starting) return;
    setState(() => _starting = true);
    final store = AppScope.read(context);
    final starter = _starter;
    final useStarter = _custom.text.trim().isEmpty && starter != null;
    final habit = Habit(
      id: store.newId(),
      name: _habitName,
      iconKey: useStarter ? starter.icon : 'check',
      color: useStarter ? starter.color : habitColors.first,
      kind: useStarter ? starter.kind : HabitKind.daily,
      target: useStarter ? starter.target : 1,
    );

    var remindersOn = _reminders;
    if (remindersOn && Reminders.supported) {
      remindersOn = await Reminders.requestPermission();
    }
    store.updateSettings(store.settings.copyWith(reminders: remindersOn));
    store.completeOnboarding(firstHabit: habit, challengeDays: _challengeDays);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView(
                controller: _pages,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (p) => setState(() => _page = p),
                children: [
                  _welcome(theme),
                  _pickHabit(theme),
                  _challenge(theme),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Row(
                mainAxisAlignment: .center,
                children: [
                  for (var i = 0; i < 3; i++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: i == _page ? 24 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: i == _page
                            ? theme.colorScheme.primary
                            : theme.colorScheme.outlineVariant,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _welcome(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: .stretch,
        children: [
          const Spacer(),
          Icon(Icons.eco, size: 96, color: theme.colorScheme.primary),
          const SizedBox(height: 24),
          Text(
            'Small habits.\nBig wins.',
            textAlign: .center,
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Pick one habit, check it off each day, and watch your streak '
            'grow. We will cheer you on.',
            textAlign: .center,
            style: theme.textTheme.bodyLarge,
          ),
          const Spacer(),
          PrimaryButton(label: "Let's go", onPressed: () => _goTo(1)),
          TextButton(
            onPressed: () => AppScope.read(context).loadSampleData(),
            child: const Text('Just explore with sample habits'),
          ),
        ],
      ),
    );
  }

  Widget _pickHabit(ThemeData theme) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text(
          'Pick your first habit',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        const Text('Start with one. You can add more any time.'),
        const SizedBox(height: 20),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final s in _starters)
              ChoiceChip(
                avatar: Icon(habitIcons[s.icon], color: s.color, size: 18),
                label: Text(s.name),
                selected: _starter == s && _custom.text.trim().isEmpty,
                onSelected: (_) => setState(() {
                  _starter = s;
                  _custom.clear();
                }),
              ),
          ],
        ),
        const SizedBox(height: 20),
        TextField(
          controller: _custom,
          textCapitalization: .sentences,
          decoration: const InputDecoration(
            labelText: 'Or write your own',
            border: OutlineInputBorder(),
          ),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 28),
        PrimaryButton(
          label: 'Next',
          onPressed: _habitName.isEmpty ? null : () => _goTo(2),
        ),
        TextButton(onPressed: () => _goTo(0), child: const Text('Back')),
      ],
    );
  }

  Widget _challenge(ThemeData theme) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text(
          'Your first challenge',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Do "$_habitName" $_challengeDays days in a row to earn your first '
          'trophy. Day 1 starts today.',
          style: theme.textTheme.bodyLarge,
        ),
        const SizedBox(height: 28),
        Row(
          children: [
            for (var i = 1; i <= _challengeDays; i++) ...[
              Expanded(
                child: AppCard(
                  color: theme.colorScheme.primaryContainer,
                  child: Column(
                    children: [
                      Text('Day', style: theme.textTheme.labelMedium),
                      Text(
                        '$i',
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
            ],
            Icon(Icons.emoji_events, size: 44, color: Colors.amber.shade700),
          ],
        ),
        const SizedBox(height: 28),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          secondary: const Icon(Icons.notifications_active_outlined),
          title: const Text('Remind me each day'),
          subtitle: const Text('A morning plan and an evening nudge'),
          value: _reminders,
          onChanged: (v) => setState(() => _reminders = v),
        ),
        const SizedBox(height: 20),
        PrimaryButton(
          label: 'Start my $_challengeDays-day challenge',
          icon: Icons.flag,
          onPressed: _starting ? null : _start,
        ),
        TextButton(onPressed: () => _goTo(1), child: const Text('Back')),
      ],
    );
  }
}
