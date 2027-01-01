import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../theme/app_theme.dart';
import '../util/dates.dart';
import '../util/haptics.dart';
import 'app_sheet.dart';
import 'pill_chip.dart';
import 'select_field.dart';

Future<DateTime?> pickDay(
  BuildContext context, {
  required String title,
  required DateTime initial,
  required DateTime first,
  required DateTime last,
}) {
  final l10n = AppLocalizations.of(context);
  final today = dayOf(DateTime.now());
  final from = dayOf(first);
  final to = dayOf(last);
  final start = dayOf(initial);
  final shown = start.isBefore(from)
      ? from
      : start.isAfter(to)
      ? to
      : start;
  final shortcuts = [
    (today, l10n.today),
    (today.subtract(const Duration(days: 1)), l10n.yesterday),
  ].where((s) => !s.$1.isBefore(from) && !s.$1.isAfter(to));
  return showAppSheet<DateTime>(
    context,
    title: title,
    builder: (context) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (shortcuts.isNotEmpty)
          ChipWrap(
            children: [
              for (final (day, label) in shortcuts)
                PillChip(
                  label: label,
                  selected: day == shown,
                  onTap: () => Navigator.of(context).pop(day),
                ),
            ],
          ),
        CalendarDatePicker(
          initialDate: shown,
          firstDate: from,
          lastDate: to,
          onDateChanged: (day) {
            Haptics.select();
            Navigator.of(context).pop(day);
          },
        ),
      ],
    ),
  );
}

class DateField extends StatelessWidget {
  const DateField({
    super.key,
    required this.label,
    required this.value,
    required this.firstDate,
    required this.lastDate,
    required this.onChanged,
    this.onSheet = false,
  });

  final String label;
  final DateTime value;
  final DateTime firstDate;
  final DateTime lastDate;
  final ValueChanged<DateTime> onChanged;
  final bool onSheet;

  @override
  Widget build(BuildContext context) => PickerField(
    label: label,
    value: formatLongDay(value),
    icon: AppIcons.calendarToday,
    onSheet: onSheet,
    onTap: () async {
      final picked = await pickDay(
        context,
        title: label,
        initial: value,
        first: firstDate,
        last: lastDate,
      );
      if (picked != null) onChanged(picked);
    },
  );
}
