import 'package:material_ui/material_ui.dart';

/// Progress shown as [total] separate segments, [filled] of them colored.
/// Good for small step counts like "day 2 of 3". For long runs (over 14) it
/// falls back to a continuous bar.
class SegmentedProgress extends StatelessWidget {
  const SegmentedProgress({
    super.key,
    required this.total,
    required this.filled,
    this.color,
    this.height = 8,
  });

  final int total;
  final int filled;
  final Color? color;
  final double height;

  @override
  Widget build(BuildContext context) {
    final color = this.color ?? Theme.of(context).colorScheme.primary;
    final track = color.withValues(alpha: 0.18);
    final radius = BorderRadius.circular(height / 2);

    if (total > 14) {
      return ClipRRect(
        borderRadius: radius,
        child: LinearProgressIndicator(
          value: total == 0 ? 0 : filled / total,
          minHeight: height,
          color: color,
          backgroundColor: track,
        ),
      );
    }
    return Row(
      children: [
        for (var i = 0; i < total; i++)
          Expanded(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              height: height,
              margin: EdgeInsets.only(left: i == 0 ? 0 : 4),
              decoration: BoxDecoration(
                color: i < filled ? color : track,
                borderRadius: radius,
              ),
            ),
          ),
      ],
    );
  }
}
