import 'package:material_ui/material_ui.dart';

/// A flat, rounded surface used for content blocks across the app.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.color,
    this.padding = const EdgeInsets.all(16),
    this.radius = defaultRadius,
  });

  /// Corner radius shared by cards and anything drawn behind them.
  static const double defaultRadius = 20;

  final Widget child;

  /// Defaults to the theme's `surfaceContainerLow`.
  final Color? color;
  final EdgeInsetsGeometry padding;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: color ?? Theme.of(context).colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
      ),
      child: Padding(padding: padding, child: child),
    );
  }
}
