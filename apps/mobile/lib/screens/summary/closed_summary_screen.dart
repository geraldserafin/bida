import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../state/budget_state.dart';
import '../../theme/app_theme.dart';
import '../../util/dates.dart';
import '../../util/money_format.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/labeled_field.dart';
import '../../widgets/surface_card.dart';

/// The happy event after a period closed (F35): what came in, what was
/// spent, and above all what went on to the next period, even when nothing
/// did.
class ClosedSummaryScreen extends StatelessWidget {
  const ClosedSummaryScreen({super.key, required this.summary});

  final ClosedSummary summary;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final alone = context.watch<BudgetState>().households.any(
      (h) => h.id == summary.householdId && h.memberCount == 1,
    );
    final c = AppColors.of(context);
    return AppScaffold(
      actions: [
        AppButton(
          label: l10n.closedOk,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: pagePadding(context, actions: true),
          children: [
            const SizedBox(height: 40),
            Center(
              child: Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  color: c.positiveContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  AppIcons.celebration,
                  size: 40,
                  weight: 300,
                  opticalSize: 40,
                  color: c.positive,
                ),
              ),
            ),
            const SizedBox(height: 24),
            Semantics(
              header: true,
              child: Text(
                l10n.closedTitle(summary.householdName),
                style: AppType.title2.copyWith(color: c.text),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              formatRange(summary.startsOn, summary.endsOn),
              textAlign: TextAlign.center,
              style: AppType.body2.copyWith(color: c.textSecondary),
            ),
            const SizedBox(height: 32),
            SurfaceCard(
              child: Column(
                children: [
                  for (final (label, minor) in [
                    (
                      l10n.closedPutIn,
                      summary.transfersMinor + summary.carryInMinor,
                    ),
                    (l10n.closedSpent, summary.spentMinor),
                  ])
                    ValueRow(
                      label: label,
                      value: formatMinor(minor),
                      spokenValue: spokenMinor(minor),
                    ),
                  ValueRow(
                    label: l10n.closedCarried,
                    value: formatMinor(summary.carryOutMinor),
                    spokenValue: spokenMinor(summary.carryOutMinor),
                    strong: true,
                    valueColor: summary.carryOutMinor > 0 ? c.positive : null,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text(
              summary.carryOutMinor <= 0
                  ? l10n.closedNothingCarried
                  : alone
                  ? l10n.closedCarriedAlone
                  : l10n.closedCarriedHint,
              textAlign: TextAlign.center,
              style: AppType.body2.copyWith(color: c.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
