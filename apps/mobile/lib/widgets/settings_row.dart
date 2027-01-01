import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../util/haptics.dart';
import 'surface_card.dart';
import 'toggle_switch.dart';

class RowGroup extends StatelessWidget {
  const RowGroup({super.key, this.title, required this.children});

  final String? title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (title != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(0, 24, 0, 8),
            child: Semantics(
              header: true,
              child: Text(
                title!,
                style: AppType.label2.copyWith(color: c.textSecondary),
              ),
            ),
          ),
        SurfaceCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              for (final (i, row) in children.indexed) ...[
                if (i > 0)
                  Divider(
                    height: 1,
                    indent:
                        row is SettingsRow && row.icon != null && !row.danger
                        ? 68
                        : 16,
                    color: c.borderDefault,
                  ),
                row,
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class ListCard extends StatelessWidget {
  const ListCard({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SurfaceCard(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    ),
  );
}

class SettingsRow extends StatelessWidget {
  const SettingsRow({
    super.key,
    required this.title,
    this.icon,
    this.subtitle,
    this.value,
    this.toggled,
    this.onToggle,
    this.trailing,
    this.onTap,
    this.danger = false,
  });

  final String title;
  final IconData? icon;
  final String? subtitle;
  final String? value;
  final bool? toggled;
  final ValueChanged<bool>? onToggle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final on = toggled;
    final tap = on == null
        ? onTap
        : onToggle == null
        ? null
        : () {
            Haptics.light();
            onToggle!(!on);
          };
    return MergeSemantics(
      child: Semantics(
        button: on == null && tap != null,
        toggled: on,
        child: InkWell(
          onTap: tap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: 16,
                vertical: on == null ? 10 : 4,
              ),
              child: Row(
                children: [
                  if (icon != null && danger) ...[
                    Icon(icon, size: 20, color: c.danger),
                    const SizedBox(width: 12),
                  ] else if (icon != null) ...[
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: c.surface3,
                        borderRadius: BorderRadius.circular(AppRadius.s),
                      ),
                      child: Icon(icon, size: 20, color: c.text),
                    ),
                    const SizedBox(width: 16),
                  ],
                  Expanded(
                    flex: 3,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: AppType.body1.copyWith(
                            color: danger ? c.danger : c.text,
                          ),
                        ),
                        if (subtitle != null)
                          Text(
                            subtitle!,
                            style: AppType.caption.copyWith(
                              color: c.textSecondary,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (value != null) ...[
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: Text(
                        value!,
                        textAlign: TextAlign.end,
                        style: AppType.body2.copyWith(color: c.textSecondary),
                      ),
                    ),
                  ],
                  if (on != null) ...[
                    const SizedBox(width: 12),
                    ExcludeSemantics(
                      child: IgnorePointer(
                        child: ToggleSwitch(
                          value: on,
                          onChanged: onToggle ?? (_) {},
                        ),
                      ),
                    ),
                  ] else if (trailing != null) ...[
                    const SizedBox(width: 8),
                    trailing!,
                  ] else if (onTap != null && !danger) ...[
                    const SizedBox(width: 4),
                    Icon(
                      AppIcons.chevronRight,
                      size: 20,
                      color: c.textTertiary,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class SheetToggle extends StatelessWidget {
  const SheetToggle({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      toggled: value,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.m),
        onTap: () {
          Haptics.light();
          onChanged(!value);
        },
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: AppType.body1.copyWith(
                    color: AppColors.of(context).text,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              ExcludeSemantics(
                child: IgnorePointer(
                  child: ToggleSwitch(value: value, onChanged: onChanged),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
