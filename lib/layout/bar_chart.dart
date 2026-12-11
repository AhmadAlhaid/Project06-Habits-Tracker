import 'package:material_ui/material_ui.dart';

/// A simple vertical bar chart for values from 0 to 1, with a label under
/// each bar. The last bar is highlighted (usually "today"). Bars grow in
/// when first shown.
class BarChart extends StatelessWidget {
  const BarChart({
    super.key,
    required this.values,
    required this.labels,
    this.color,
    this.height = 140,
  }) : assert(values.length == labels.length);

  final List<double> values;
  final List<String> labels;
  final Color? color;
  final double height;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = this.color ?? theme.colorScheme.primary;
    return SizedBox(
      height: height,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 700),
        curve: Curves.easeOutCubic,
        builder: (context, grow, _) => Row(
          crossAxisAlignment: .stretch,
          children: [
            for (var i = 0; i < values.length; i++)
              Expanded(
                child: Semantics(
                  label: '${labels[i]}: ${(values[i] * 100).round()}%',
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: Column(
                      children: [
                        Expanded(
                          child: Align(
                            alignment: .bottomCenter,
                            child: FractionallySizedBox(
                              heightFactor: (values[i].clamp(0.0, 1.0) * grow)
                                  .clamp(0.04, 1.0),
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: i == values.length - 1
                                      ? color
                                      : color.withValues(alpha: 0.45),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: const SizedBox.expand(),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          labels[i],
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.outline,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
