import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../core/dates.dart';

/// A GitHub-style grid of days: one column per week (Monday on top), the
/// latest week on the right. Each cell's shade comes from [valueFor] (0 to 1).
class DayHeatmap extends StatelessWidget {
  const DayHeatmap({
    super.key,
    required this.valueFor,
    required this.color,
    this.weeks = 16,
  });

  final double Function(DateTime day) valueFor;
  final Color color;
  final int weeks;

  static const _gap = 4.0;

  @override
  Widget build(BuildContext context) {
    final today = currentDay();
    final firstMonday = addDays(today, -(today.weekday - 1) - (weeks - 1) * 7);
    final empty = color.withValues(alpha: 0.08);

    return LayoutBuilder(
      builder: (context, constraints) {
        final cell = math.min(
          18.0,
          (constraints.maxWidth - _gap * (weeks - 1)) / weeks,
        );
        return Row(
          mainAxisAlignment: .end,
          children: [
            for (var w = 0; w < weeks; w++)
              Padding(
                padding: EdgeInsets.only(left: w == 0 ? 0 : _gap),
                child: Column(
                  children: [
                    for (var d = 0; d < 7; d++)
                      Builder(
                        builder: (_) {
                          final day = addDays(firstMonday, w * 7 + d);
                          final future = day.isAfter(today);
                          final v = future ? 0.0 : valueFor(day);
                          return Container(
                            width: cell,
                            height: cell,
                            margin: EdgeInsets.only(top: d == 0 ? 0 : _gap),
                            decoration: BoxDecoration(
                              color: future
                                  ? Colors.transparent
                                  : v <= 0
                                  ? empty
                                  : color.withValues(alpha: 0.3 + 0.7 * v),
                              borderRadius: BorderRadius.circular(3),
                              border: day == today
                                  ? Border.all(color: color, width: 1.5)
                                  : null,
                            ),
                          );
                        },
                      ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}
