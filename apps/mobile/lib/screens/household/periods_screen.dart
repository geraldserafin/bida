import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../state/budget_state.dart';
import '../../theme/app_theme.dart';
import '../../theme/envelope_visuals.dart';
import '../../util/dates.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/labeled_field.dart';
import '../../widgets/remote_data.dart';
import '../../widgets/screen_header.dart';
import '../../widgets/settings_row.dart';
import '../../widgets/transaction_row.dart';
import 'household_screen.dart';

/// The periods of the household, newest first; a closed one shows how it
/// ended.
class PeriodsScreen extends StatelessWidget {
  const PeriodsScreen({super.key, required this.household});
  final Household household;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = context.watch<BudgetState>();
    return AppScaffold(
      topBar: FormTopBar(title: l10n.periods, where: household.name),
      body: RemoteData<List<Period>>(
        version: state.version,
        load: () => state.repository.periods(household.id),
        builder: (context, periods) => ListView(
          padding: pagePadding(context),
          children: [
            RowGroup(
              children: [
                for (final p in periods)
                  SettingsRow(
                    title: formatRange(p.startsOn, p.endsOn),
                    subtitle: switch (p.status) {
                      PeriodStatus.current => l10n.currentPeriod,
                      PeriodStatus.next => l10n.nextPeriod,
                      PeriodStatus.closed => l10n.closedPeriod,
                    },
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => PeriodScreen(period: p),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// One period: its piggy bank, the envelopes by what was spent (F17), the
/// shares (F33).
class PeriodScreen extends StatelessWidget {
  const PeriodScreen({super.key, required this.period});
  final Period period;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = context.watch<BudgetState>();
    return AppScaffold(
      topBar: FormTopBar(title: formatRange(period.startsOn, period.endsOn)),
      body: RemoteData<PeriodSummary>(
        version: state.version,
        load: () => state.repository.periodSummary(period.id),
        builder: (context, s) => ListView(
          padding: pagePadding(context),
          children: [
            PiggyBank(summary: s, expanded: true),
            SectionHeader(l10n.envelopes),
            if (s.spentMinor == 0)
              EmptyState(
                icon: AppIcons.receiptLong,
                title: l10n.noExpensesInPeriod,
              )
            else
              ListCard(
                children: [
                  for (final e in s.envelopes.where((e) => e.spentMinor > 0))
                    EnvelopeRow(
                      color: e.envelope.displayColor,
                      icon: e.envelope.displayIcon,
                      name: e.name,
                      spentMinor: e.spentMinor,
                      planMinor: e.planMinor,
                      note: l10n.shareOfSpending(
                        e.sharePercent.toStringAsFixed(1).replaceAll('.', ','),
                      ),
                    ),
                ],
              ),
            SharesCard(summary: s),
          ],
        ),
      ),
    );
  }
}
