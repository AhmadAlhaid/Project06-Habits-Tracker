import 'package:material_ui/material_ui.dart';

import 'app_card.dart';

/// Swipe right-to-left to delete [child], revealing a rounded red background.
class SwipeToDelete extends StatelessWidget {
  const SwipeToDelete({
    super.key,
    required this.itemKey,
    required this.onDelete,
    required this.child,
    this.radius = AppCard.defaultRadius,
  });

  /// Must uniquely identify the item among its siblings.
  final Key itemKey;
  final VoidCallback onDelete;
  final Widget child;

  /// Match this to the child's corner radius.
  final double radius;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Dismissible(
      key: itemKey,
      direction: .endToStart,
      onDismissed: (_) => onDelete(),
      background: Container(
        alignment: .centerRight,
        padding: const EdgeInsets.only(right: 24),
        decoration: BoxDecoration(
          color: colors.errorContainer,
          borderRadius: BorderRadius.circular(radius),
        ),
        child: Icon(Icons.delete, color: colors.onErrorContainer),
      ),
      child: child,
    );
  }
}
