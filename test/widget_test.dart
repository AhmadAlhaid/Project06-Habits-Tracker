import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:habits_tracker/main.dart';

void main() {
  testWidgets('shows demo habits and adds a new one', (tester) async {
    await tester.pumpWidget(const HabitsApp());

    expect(find.text('My Habits'), findsOneWidget);
    expect(find.text('Workout'), findsOneWidget);

    await tester.tap(find.text('New habit'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Stretch');
    await tester.pump();
    await tester.tap(find.text('Add habit'));
    await tester.pumpAndSettle();

    // The new habit may be below the fold.
    await tester.scrollUntilVisible(find.text('Stretch'), 200);
    expect(find.text('Stretch'), findsOneWidget);
  });

  testWidgets('toggling today updates the progress header', (tester) async {
    await tester.pumpWidget(const HabitsApp());

    // Demo data: water + workout are done today.
    expect(find.text('2 of 4 completed'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Mark done').first);
    await tester.pump();

    expect(find.text('3 of 4 completed'), findsOneWidget);
  });
}
