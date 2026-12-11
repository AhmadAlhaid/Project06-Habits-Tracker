import 'package:material_ui/material_ui.dart';

import 'app/app_shell.dart';
import 'app/app_store.dart';
import 'app/reminders.dart';
import 'features/onboarding/screens/onboarding_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = await AppStore.load();
  await Reminders.init();
  runApp(HabitsApp(store: store));
}

class HabitsApp extends StatefulWidget {
  const HabitsApp({super.key, required this.store});

  final AppStore store;

  @override
  State<HabitsApp> createState() => _HabitsAppState();
}

class _HabitsAppState extends State<HabitsApp> {
  late final AppLifecycleListener _lifecycle;

  AppStore get _store => widget.store;

  @override
  void initState() {
    super.initState();
    // Keep the reminder schedule in step with the data: done habits drop out
    // of today's nudges, and the "come back" nudge moves further out.
    _store.addListener(_reschedule);
    _reschedule();
    _lifecycle = AppLifecycleListener(
      onResume: () {
        _store.refresh(); // The day may have changed while away.
        _reschedule();
      },
    );
  }

  void _reschedule() => Reminders.reschedule(_store);

  @override
  void dispose() {
    _lifecycle.dispose();
    _store.removeListener(_reschedule);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      store: _store,
      child: MaterialApp(
        title: 'Habits',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(colorScheme: .fromSeed(seedColor: Colors.indigo)),
        darkTheme: ThemeData(
          colorScheme: .fromSeed(seedColor: Colors.indigo, brightness: .dark),
        ),
        // The app targets phones. Web is only used for testing, so on wide
        // browser windows we clamp the UI to a phone-sized column.
        builder: (context, child) => ColoredBox(
          color: Colors.black,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 430),
              child: child,
            ),
          ),
        ),
        home: ListenableBuilder(
          listenable: _store,
          builder: (context, _) => AnimatedSwitcher(
            duration: const Duration(milliseconds: 400),
            child: _store.onboarded
                ? const AppShell(key: ValueKey('shell'))
                : const OnboardingScreen(key: ValueKey('onboarding')),
          ),
        ),
      ),
    );
  }
}
