import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../util/haptics.dart';

class ToggleSwitch extends StatelessWidget {
  const ToggleSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.semanticLabel,
  });

  final bool value;

  /// Null disables the switch.
  final ValueChanged<bool>? onChanged;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final enabled = onChanged != null;
    final duration = AppMotion.of(context, AppMotion.d150);
    final thumb = value ? 24.0 : 16.0;
    return Semantics(
      toggled: value,
      label: semanticLabel,
      enabled: enabled,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: !enabled
            ? null
            : () {
                Haptics.light();
                onChanged!(!value);
              },
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: AnimatedContainer(
            duration: duration,
            curve: AppMotion.standard,
            width: 52,
            height: 32,
            decoration: ShapeDecoration(
              color: !enabled
                  ? (value ? c.surface4 : c.surface2)
                  : value
                  ? c.primary
                  : c.surface3,
              shape: StadiumBorder(
                side: value
                    ? BorderSide.none
                    : BorderSide(
                        color: enabled ? c.borderStrong : c.borderDefault,
                        width: 2,
                      ),
              ),
            ),
            child: AnimatedAlign(
              duration: duration,
              curve: AppMotion.standard,
              alignment: value ? Alignment.centerRight : Alignment.centerLeft,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: value ? 4 : 8),
                child: AnimatedContainer(
                  duration: duration,
                  curve: AppMotion.standard,
                  width: thumb,
                  height: thumb,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: !enabled
                        ? c.textDisabled
                        : value
                        ? c.onPrimary
                        : c.textSecondary,
                  ),
                  child: value
                      ? Icon(
                          AppIcons.check,
                          size: 16,
                          color: enabled ? c.primary : c.surface4,
                        )
                      : null,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
