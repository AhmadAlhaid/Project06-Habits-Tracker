import 'package:material_ui/material_ui.dart';

/// A flat, rounded surface used for content blocks across the app.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.color,
    this.padding = const EdgeInsets.all(16),
    this.radius = defaultRadius,
    this.onTap,
  });

  /// Corner radius shared by cards and anything drawn behind them.
  static const double defaultRadius = 20;

  final Widget child;

  /// Defaults to the theme's `surfaceContainerLow`.
  final Color? color;
  final EdgeInsetsGeometry padding;
  final double radius;

  /// Makes the whole card tappable, with an ink ripple.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: color ?? Theme.of(context).colorScheme.surfaceContainerLow,
      clipBehavior: onTap == null ? Clip.none : Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
      ),
      child: onTap == null
          ? Padding(padding: padding, child: child)
          : InkWell(
              onTap: onTap,
              child: Padding(padding: padding, child: child),
            ),
    );
  }
}
