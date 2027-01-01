import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'app_sheet.dart';
import 'labeled_field.dart';
import 'pressable.dart';

class PickerField extends StatelessWidget {
  const PickerField({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.onTap,
    this.onSheet = false,
    this.semanticHint,
  });

  final String label;
  final String value;
  final IconData icon;
  final VoidCallback? onTap;
  final bool onSheet;
  final String? semanticHint;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(child: FieldLabel(label)),
        const SizedBox(height: 8),
        Pressable(
          onTap: onTap,
          scale: 1,
          color: onSheet ? c.surface3 : c.surface2,
          semanticLabel: '$label, $value',
          semanticHint: semanticHint,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.m),
            side: BorderSide(
              color: onTap == null ? c.borderDefault : c.borderStrong,
            ),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      value,
                      style: AppType.body1.copyWith(color: c.text),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Icon(icon, size: 20, color: c.textSecondary),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class SelectField<T> extends StatelessWidget {
  const SelectField({
    super.key,
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
    this.onSheet = false,
  });

  final String label;
  final T value;
  final List<(T, String)> options;
  final ValueChanged<T> onChanged;
  final bool onSheet;

  @override
  Widget build(BuildContext context) => PickerField(
    label: label,
    value: options.where((o) => o.$1 == value).firstOrNull?.$2 ?? '',
    icon: AppIcons.expandMore,
    onSheet: onSheet,
    onTap: () async {
      final chosen = await chooseFromSheet<T>(
        context,
        title: label,
        selected: value,
        options: [for (final (v, text) in options) SheetOption(v, text)],
      );
      if (chosen != null) onChanged(chosen);
    },
  );
}
