import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../util/haptics.dart';
import 'pressable.dart';

class PillChip extends StatelessWidget {
  const PillChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;

  /// Null disables the chip.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final color = onTap == null && !selected
        ? c.textDisabled
        : selected
        ? c.onPrimaryContainer
        : c.textSecondary;
    final tap = onTap == null
        ? null
        : () {
            Haptics.select();
            onTap!();
          };
    return TouchTarget(
      onTap: tap,
      child: Pressable(
        onTap: tap,
        selected: selected,
        scale: 1,
        color: selected ? c.primaryContainer : Colors.transparent,
        contentColor: color,
        shape: StadiumBorder(
          side: BorderSide(
            color: selected
                ? c.primaryContainer
                : onTap == null
                ? c.borderDefault
                : c.borderStrong,
          ),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 36),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: selected ? 12 : 16,
              vertical: 6,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedSize(
                  duration: AppMotion.of(context, AppMotion.d150),
                  curve: AppMotion.standard,
                  child: selected
                      ? Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: Icon(AppIcons.check, size: 18, color: color),
                        )
                      : const SizedBox.shrink(),
                ),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppType.label2.copyWith(color: color),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ActionChipPill extends StatelessWidget {
  const ActionChipPill({
    super.key,
    required this.label,
    required this.icon,
    required this.onTap,
    this.empty = false,
    this.changed = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback? onTap;
  final bool empty;
  final bool changed;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final text = onTap == null
        ? c.textDisabled
        : changed
        ? c.onPrimaryContainer
        : empty
        ? c.textSecondary
        : c.text;
    return TouchTarget(
      onTap: onTap,
      child: Pressable(
        onTap: onTap,
        scale: 1,
        color: changed ? c.primaryContainer : c.surface2,
        contentColor: text,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 36),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 6, 16, 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  size: 18,
                  color: changed || onTap == null ? text : c.textSecondary,
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppType.label2.copyWith(color: text),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Chips that wrap onto as many lines as they need.
class ChipWrap extends StatelessWidget {
  const ChipWrap({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Wrap(spacing: 8, children: children);
}

/// Two or more options side by side on a tray, one of them chosen: the
/// design's tab switch ("Stała / Szacunkowa", "Wpłaty / Wydatki").
class SegmentedPills<T> extends StatelessWidget {
  const SegmentedPills({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
    this.onSheet = false,
  });

  /// The value and label of each option, in order.
  final List<(T, String)> options;
  final T selected;

  /// Null disables switching.
  final ValueChanged<T>? onChanged;
  final bool onSheet;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final index = options.indexWhere((o) => o.$1 == selected);
    final duration = AppMotion.of(context, AppMotion.d150);
    return Container(
      constraints: const BoxConstraints(minHeight: 44),
      padding: const EdgeInsets.all(4),
      decoration: ShapeDecoration(
        color: onSheet ? c.surface3 : c.surface2,
        shape: const StadiumBorder(),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: AnimatedAlign(
              duration: duration,
              curve: AppMotion.standard,
              alignment: Alignment(
                options.length < 2 ? 0 : index * 2 / (options.length - 1) - 1,
                0,
              ),
              child: FractionallySizedBox(
                widthFactor: 1 / options.length,
                heightFactor: 1,
                child: DecoratedBox(
                  decoration: ShapeDecoration(
                    color: c.surface4,
                    shape: const StadiumBorder(),
                  ),
                ),
              ),
            ),
          ),
          Row(
            children: [
              for (final (value, label) in options)
                Expanded(
                  child: Semantics(
                    inMutuallyExclusiveGroup: true,
                    selected: value == selected,
                    button: true,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: onChanged == null || value == selected
                          ? null
                          : () {
                              Haptics.select();
                              onChanged!(value);
                            },
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 36),
                        child: Center(
                          heightFactor: 1,
                          child: AnimatedDefaultTextStyle(
                            duration: AppMotion.of(context, AppMotion.d100),
                            style: AppType.label2.copyWith(
                              color: value == selected
                                  ? c.text
                                  : c.textSecondary,
                            ),
                            child: Text(
                              label,
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
