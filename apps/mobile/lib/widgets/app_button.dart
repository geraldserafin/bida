import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'pressable.dart';

enum ButtonKind { primary, tonal, secondary, text, danger, dangerText }

enum ButtonSize {
  l(56, 24, 24, 8),
  m(48, 20, 20, 8),
  s(36, 12, 20, 4);

  const ButtonSize(this.height, this.padding, this.icon, this.gap);

  final double height;
  final double padding;
  final double icon;
  final double gap;
}

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.kind = ButtonKind.primary,
    this.size = ButtonSize.l,
    this.busy = false,
    this.icon,
    this.raised = false,
  });

  final String label;

  /// Null disables the button.
  final VoidCallback? onPressed;
  final ButtonKind kind;
  final ButtonSize size;
  final bool busy;
  final IconData? icon;
  final bool raised;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final disabled = onPressed == null && !busy;
    final (Color fill, Color content, Color? border) = switch (kind) {
      ButtonKind.primary => (c.primary, c.onPrimary, null),
      ButtonKind.tonal => (raised ? c.surface4 : c.surface3, c.text, null),
      ButtonKind.secondary => (Colors.transparent, c.text, c.borderStrong),
      ButtonKind.text => (Colors.transparent, c.primary, null),
      ButtonKind.danger => (c.dangerContainer, c.onDangerContainer, null),
      ButtonKind.dangerText => (Colors.transparent, c.danger, null),
    };
    final (Color offFill, Color? offBorder) = switch (kind) {
      ButtonKind.primary => (raised ? c.surface4 : c.surface3, null),
      ButtonKind.tonal || ButtonKind.danger => (c.surface2, null),
      ButtonKind.secondary => (Colors.transparent, c.borderDefault),
      ButtonKind.text || ButtonKind.dangerText => (Colors.transparent, null),
    };
    final color = disabled ? c.textDisabled : content;
    final side = disabled ? offBorder : border;
    final shownIcon =
        icon ?? (kind == ButtonKind.dangerText ? AppIcons.delete : null);
    final tap = busy ? null : onPressed;

    final text = Text(
      label,
      maxLines: 2,
      textAlign: TextAlign.center,
      overflow: TextOverflow.ellipsis,
      style: (size == ButtonSize.s ? AppType.label2 : AppType.label1).copyWith(
        color: color,
      ),
    );
    final button = Pressable(
      onTap: tap,
      color: disabled ? offFill : fill,
      contentColor: color,
      pressedOpacity: kind == ButtonKind.primary ? 0.12 : 0.10,
      shape: StadiumBorder(
        side: side == null ? BorderSide.none : BorderSide(color: side),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: size.height,
          minWidth: size == ButtonSize.s ? 64 : 96,
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: size.padding, vertical: 4),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Opacity(
                opacity: busy ? 0 : 1,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (shownIcon != null) ...[
                      Icon(shownIcon, size: size.icon, color: color),
                      SizedBox(width: size.gap),
                    ],
                    Flexible(child: text),
                  ],
                ),
              ),
              if (busy)
                SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    strokeCap: StrokeCap.round,
                    color: content,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    return size == ButtonSize.s
        ? TouchTarget(onTap: tap, child: button)
        : button;
  }
}

/// The small rounded button inside list rows ("Potwierdź", "Usuń", "Anuluj").
class SmallButton extends StatelessWidget {
  const SmallButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.outlined = false,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;

  /// Outlined (Usuń, Anuluj) rather than filled grey (Potwierdź).
  final bool outlined;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => AppButton(
    label: label,
    icon: icon,
    size: ButtonSize.s,
    kind: outlined ? ButtonKind.secondary : ButtonKind.tonal,
    onPressed: onPressed,
  );
}
