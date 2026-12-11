import 'package:material_ui/material_ui.dart';

import 'confetti.dart';
import 'primary_button.dart';

/// A full-screen "you did it" moment: a bouncing badge, confetti, and up to
/// two actions. Returns true for the primary action, false for the secondary
/// one, and null if dismissed.
Future<bool?> showCelebration(
  BuildContext context, {
  required IconData icon,
  required String title,
  required String message,
  required String primaryLabel,
  String? secondaryLabel,
  Color? color,
}) {
  showConfetti(context, count: 80);
  return showGeneralDialog<bool>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Close',
    barrierColor: Colors.black54,
    transitionDuration: const Duration(milliseconds: 350),
    pageBuilder: (context, _, _) => _Celebration(
      icon: icon,
      title: title,
      message: message,
      primaryLabel: primaryLabel,
      secondaryLabel: secondaryLabel,
      color: color ?? Theme.of(context).colorScheme.primary,
    ),
    transitionBuilder: (context, animation, _, child) => ScaleTransition(
      scale: CurvedAnimation(parent: animation, curve: Curves.easeOutBack),
      child: FadeTransition(opacity: animation, child: child),
    ),
  );
}

class _Celebration extends StatelessWidget {
  const _Celebration({
    required this.icon,
    required this.title,
    required this.message,
    required this.primaryLabel,
    required this.secondaryLabel,
    required this.color,
  });

  final IconData icon;
  final String title;
  final String message;
  final String primaryLabel;
  final String? secondaryLabel;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final secondaryLabel = this.secondaryLabel;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Material(
          color: theme.colorScheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(32),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 32, 24, 16),
            child: Column(
              mainAxisSize: .min,
              crossAxisAlignment: .stretch,
              children: [
                Center(
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0.3, end: 1),
                    duration: const Duration(milliseconds: 900),
                    curve: Curves.elasticOut,
                    builder: (_, scale, child) =>
                        Transform.scale(scale: scale, child: child),
                    child: Container(
                      width: 112,
                      height: 112,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: color.withValues(alpha: 0.18),
                        border: Border.all(color: color, width: 4),
                      ),
                      child: Icon(icon, size: 60, color: color),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  title,
                  textAlign: .center,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  message,
                  textAlign: .center,
                  style: theme.textTheme.bodyLarge,
                ),
                const SizedBox(height: 28),
                PrimaryButton(
                  label: primaryLabel,
                  onPressed: () => Navigator.pop(context, true),
                ),
                if (secondaryLabel != null)
                  TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: Text(secondaryLabel),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
