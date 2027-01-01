import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'dashed_border.dart';
import 'pressable.dart';

/// How a [SurfaceCard] is outlined.
enum CardOutline {
  /// the hairline border of every card
  normal,

  /// dashed amber: the card holds an estimated amount
  estimate,

  selected,
}

/// A rounded card on the "powierzchnia" surface, the building block of most
/// screens of the design.
class SurfaceCard extends StatelessWidget {
  const SurfaceCard({
    super.key,
    required this.child,
    this.outline = CardOutline.normal,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.semanticLabel,
  });

  final Widget child;
  final CardOutline outline;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.l),
      side: switch (outline) {
        CardOutline.normal => BorderSide(color: c.border),
        CardOutline.selected => BorderSide(color: c.primary, width: 2),
        CardOutline.estimate => BorderSide.none,
      },
    );
    final color = outline == CardOutline.selected
        ? Color.alphaBlend(
            c.primaryContainer.withValues(alpha: 0.40),
            c.surface,
          )
        : c.surface;
    final content = Padding(padding: padding, child: child);
    Widget card = onTap == null
        ? Material(
            color: color,
            shape: shape,
            clipBehavior: Clip.antiAlias,
            child: content,
          )
        : Pressable(
            onTap: onTap,
            color: color,
            shape: shape,
            scale: 0.98,
            semanticLabel: semanticLabel,
            child: content,
          );
    if (outline == CardOutline.estimate) {
      card = DashedBorder(color: c.warning, radius: AppRadius.l, child: card);
    }
    return card;
  }
}
