import 'dart:ui';

import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../theme/app_theme.dart';
import 'pressable.dart';

/// The four places of the app, in the order of the bottom menu.
enum AppTab { dashboard, history, recurring, household }

class BottomMenu extends StatelessWidget {
  const BottomMenu({
    super.key,
    required this.current,
    required this.onSelect,
    required this.onAdd,
    required this.onAddMenu,
  });

  final AppTab current;
  final ValueChanged<AppTab> onSelect;
  final VoidCallback onAdd;
  final VoidCallback onAddMenu;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = AppColors.of(context);
    final opaque = MediaQuery.highContrastOf(context);
    final bar = DecoratedBox(
      decoration: BoxDecoration(
        color: opaque ? c.surface : c.bar,
        border: Border(top: BorderSide(color: c.border)),
      ),
      child: SafeArea(
        top: false,
        child: MediaQuery.withNoTextScaling(
          child: SizedBox(
            height: 64,
            child: Row(
              children: [
                _tab(AppTab.dashboard, l10n.dashboard, AppIcons.home),
                _tab(AppTab.history, l10n.history, AppIcons.receiptLong),
                Expanded(
                  child: Center(
                    child: Tooltip(
                      message: l10n.newExpense,
                      excludeFromSemantics: true,
                      triggerMode: TooltipTriggerMode.manual,
                      child: Pressable(
                        key: const Key('add'),
                        onTap: onAdd,
                        onLongPress: onAddMenu,
                        color: c.primary,
                        contentColor: c.onPrimary,
                        pressedOpacity: 0.12,
                        scale: 0.92,
                        shape: const CircleBorder(),
                        semanticLabel: l10n.newExpense,
                        semanticHint: l10n.addHint,
                        child: SizedBox.square(
                          dimension: 56,
                          child: Icon(
                            AppIcons.add,
                            size: 28,
                            weight: 500,
                            color: c.onPrimary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                _tab(AppTab.recurring, l10n.recurringTab, AppIcons.autorenew),
                _tab(
                  AppTab.household,
                  l10n.householdTab,
                  AppIcons.accountBalanceWallet,
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (opaque) return bar;
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: bar,
      ),
    );
  }

  Widget _tab(AppTab tab, String label, IconData icon) => Expanded(
    child: _MenuItem(
      label: label,
      icon: icon,
      active: tab == current,
      onTap: () => onSelect(tab),
    ),
  );
}

class _MenuItem extends StatelessWidget {
  const _MenuItem({
    required this.label,
    required this.icon,
    required this.active,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final duration = AppMotion.of(context, AppMotion.d150);
    final narrow = MediaQuery.sizeOf(context).width < 360;
    return Semantics(
      container: true,
      selected: active,
      button: true,
      label: narrow ? label : null,
      child: InkResponse(
        onTap: onTap,
        containedInkWell: true,
        highlightShape: BoxShape.rectangle,
        child: Column(
          children: [
            SizedBox(height: narrow ? 16 : 6),
            AnimatedContainer(
              duration: duration,
              curve: AppMotion.standard,
              width: active ? 56 : 28,
              height: 32,
              decoration: ShapeDecoration(
                color: active
                    ? c.primaryContainer
                    : c.primaryContainer.withValues(alpha: 0),
                shape: const StadiumBorder(),
              ),
              child: OverflowBox(
                maxWidth: 56,
                child: TweenAnimationBuilder<double>(
                  tween: Tween(end: active ? 1 : 0),
                  duration: duration,
                  builder: (context, fill, _) => Icon(
                    icon,
                    fill: fill,
                    color: active ? c.onPrimaryContainer : c.textSecondary,
                  ),
                ),
              ),
            ),
            if (!narrow) ...[
              const SizedBox(height: 4),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.fade,
                softWrap: false,
                style: AppType.label3.copyWith(
                  color: active ? c.text : c.textSecondary,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
