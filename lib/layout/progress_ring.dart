import 'package:material_ui/material_ui.dart';

/// A circular progress indicator with the percentage in the middle.
class ProgressRing extends StatelessWidget {
  const ProgressRing({
    super.key,
    required this.value,
    this.size = 64,
    this.strokeWidth = 7,
  });

  /// From 0.0 to 1.0.
  final double value;
  final double size;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        fit: .expand,
        children: [
          CircularProgressIndicator(
            value: value,
            strokeWidth: strokeWidth,
            strokeCap: .round,
            backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.15),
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
