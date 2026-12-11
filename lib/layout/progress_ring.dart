import 'package:material_ui/material_ui.dart';

/// A circular progress indicator with the percentage in the middle.
class ProgressRing extends StatelessWidget {
  const ProgressRing({
    super.key,
    required this.value,
    this.size = 64,
    this.strokeWidth = 7,
    this.color,
  });

  /// From 0.0 to 1.0.
  final double value;
  final double size;
  final double strokeWidth;

  /// Defaults to the theme's primary color.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        fit: .expand,
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(end: value),
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeOutCubic,
            builder: (_, v, _) => CircularProgressIndicator(
              value: v,
              color: color,
              strokeWidth: strokeWidth,
              strokeCap: .round,
              backgroundColor: (color ?? theme.colorScheme.primary).withValues(
                alpha: 0.15,
              ),
            ),
          ),
          Center(
            child: Text(
              '${(value * 100).round()}%',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
