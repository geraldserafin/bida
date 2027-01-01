import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_sheet.dart';
import '../../widgets/date_field.dart';
import '../../widgets/pill_chip.dart';
import '../../widgets/select_field.dart';

/// "co miesiąc od 1.", "co 2 tygodnie", "ręcznie".
String cycleLabel(AppLocalizations l10n, Cycle cycle) => switch (cycle.kind) {
  CycleKind.monthly => l10n.cycleMonthlyFrom(cycle.day ?? 1),
  CycleKind.weeks => l10n.cycleEveryWeeks(cycle.weeks ?? 1),
  CycleKind.manual => l10n.cycleManual,
};

/// Picks how a household cuts time into periods (F24).
class CycleEditor extends StatelessWidget {
  const CycleEditor({
    super.key,
    required this.cycle,
    required this.onChanged,
    this.weeksFrom,
    this.onSheet = false,
  });

  final Cycle cycle;
  final DateTime? weeksFrom;
  final ValueChanged<Cycle> onChanged;
  final bool onSheet;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ChipWrap(
          children: [
            PillChip(
              label: l10n.cycleMonthly,
              selected: cycle.kind == CycleKind.monthly,
              onTap: () => onChanged(Cycle.monthly(cycle.day ?? 1)),
            ),
            PillChip(
              label: l10n.cycleWeeks,
              selected: cycle.kind == CycleKind.weeks,
              onTap: () => onChanged(
                Cycle(
                  kind: CycleKind.weeks,
                  weeks: cycle.weeks ?? 2,
                  anchorOn: cycle.anchorOn ?? weeksFrom ?? DateTime.now(),
                ),
              ),
            ),
            PillChip(
              label: l10n.cycleManual,
              selected: cycle.kind == CycleKind.manual,
              onTap: () => onChanged(const Cycle(kind: CycleKind.manual)),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (cycle.kind == CycleKind.monthly)
          SelectField<int>(
            label: l10n.cycleStart,
            value: cycle.day ?? 1,
            onSheet: onSheet,
            options: [
              for (var d = 1; d <= 31; d++) (d, l10n.cycleMonthlyFrom(d)),
            ],
            onChanged: (d) => onChanged(Cycle.monthly(d)),
          ),
        if (cycle.kind == CycleKind.weeks) ...[
          SelectField<int>(
            label: l10n.frequency,
            value: cycle.weeks ?? 1,
            onSheet: onSheet,
            options: [
              for (var w = 1; w <= 8; w++) (w, l10n.cycleEveryWeeks(w)),
            ],
            onChanged: (w) => onChanged(
              Cycle(kind: CycleKind.weeks, weeks: w, anchorOn: cycle.anchorOn),
            ),
          ),
          const SizedBox(height: 16),
          DateField(
            label: l10n.cycleStart,
            onSheet: onSheet,
            value: cycle.anchorOn ?? DateTime.now(),
            firstDate: DateTime(2000),
            lastDate: DateTime(2100),
            onChanged: (day) => onChanged(
              Cycle(kind: CycleKind.weeks, weeks: cycle.weeks, anchorOn: day),
            ),
          ),
        ],
        if (cycle.kind == CycleKind.manual)
          Text(
            l10n.cycleManualHint,
            style: AppType.body2.copyWith(
              color: AppColors.of(context).textSecondary,
            ),
          ),
      ],
    );
  }
}

Future<Cycle?> showCyclePicker(
  BuildContext context,
  Cycle initial, {
  DateTime? weeksFrom,
}) {
  var cycle = initial;
  final l10n = AppLocalizations.of(context);
  return showAppSheet<Cycle>(
    context,
    title: l10n.cycle,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CycleEditor(
            cycle: cycle,
            weeksFrom: weeksFrom,
            onSheet: true,
            onChanged: (c) => setState(() => cycle = c),
          ),
          const SizedBox(height: 24),
          AppButton(
            label: l10n.save,
            raised: true,
            onPressed: () => Navigator.of(ctx).pop(cycle),
          ),
        ],
      ),
    ),
  );
}
