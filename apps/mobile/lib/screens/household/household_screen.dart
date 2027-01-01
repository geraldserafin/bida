import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../state/budget_state.dart';
import '../../theme/app_theme.dart';
import '../../theme/envelope_visuals.dart';
import '../../util/dates.dart';
import '../../util/money_format.dart';
import '../../util/money_steps.dart';
import '../../widgets/amount_text.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/app_sheet.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/error_view.dart';
import '../../widgets/labeled_field.dart';
import '../../widgets/messages.dart';
import '../../widgets/progress_bar.dart';
import '../../widgets/screen_header.dart';
import '../../widgets/settings_row.dart';
import '../../widgets/skeleton.dart';
import '../../widgets/surface_card.dart';
import '../../widgets/transaction_row.dart';
import '../add_expense/add_expense_screen.dart';
import '../setup_wizard/setup_wizard_screen.dart';
import 'envelopes_screen.dart';
import 'household_settings_screen.dart';
import 'log_screen.dart';
import 'members_screen.dart';
import 'periods_screen.dart';
import 'plan_editor_screen.dart';

Future<void> _push(BuildContext context, Widget screen) =>
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));

/// The household tab: its piggy bank in the current or the next period,
/// the plans of its envelopes and who has how much in it.
class HouseholdScreen extends StatelessWidget {
  const HouseholdScreen({super.key});

  Future<void> _choose(BuildContext context, Household household) async {
    final l10n = AppLocalizations.of(context);
    final state = context.read<BudgetState>();
    final id = await chooseFromSheet<String>(
      context,
      title: l10n.chooseHousehold,
      selected: household.id,
      options: [
        for (final h in state.households) SheetOption(h.id, h.name),
        SheetOption('+', l10n.newHousehold, leading: const Icon(AppIcons.add)),
      ],
    );
    if (id == null || !context.mounted) return;
    if (id == '+') {
      await _push(context, const SetupWizardScreen());
    } else {
      await attemptMoney(context, () => state.selectHousehold(id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = context.watch<BudgetState>();
    final household = state.household;
    final summary = state.summary;
    if (state.isLoading) {
      return const AppScaffold(body: SafeArea(child: LoadingRows(hero: true)));
    }
    if (state.loadError != null) {
      return AppScaffold(
        body: SafeArea(
          child: ErrorView(error: state.loadError!, onRetry: state.load),
        ),
      );
    }
    if (household == null || summary == null) {
      return AppScaffold(
        body: SafeArea(
          child: EmptyState(
            icon: AppIcons.home,
            title: l10n.wizardStartTitle,
            body: l10n.wizardStartBody,
            action: l10n.wizardStart,
            main: true,
            onAction: () => _push(context, const SetupWizardScreen()),
          ),
        ),
      );
    }
    final open = summary.period.isOpen;
    return TabPage(
      title: household.name,
      onTitle: () => _choose(context, household),
      onRefresh: state.refresh,
      children: [
        if (household.frozen) ...[
          NoticeBanner(tone: NoticeTone.warning, title: l10n.errMemberFrozen),
          const SizedBox(height: 16),
        ] else if (summary.plansExceedBalance && open) ...[
          NoticeBanner(
            tone: NoticeTone.warning,
            title: l10n.plansExceedBalance,
            actions: [
              (
                l10n.changePlan,
                () => _push(context, PlanEditorScreen(summary: summary)),
              ),
            ],
          ),
          const SizedBox(height: 16),
        ],
        _PeriodSwitch(household: household, shown: summary.period),
        const SizedBox(height: 16),
        PiggyBank(summary: summary),
        if (open) ...[
          const SizedBox(height: 16),
          _MoneyButtons(summary: summary),
        ],
        _Plans(summary: summary),
        SharesCard(summary: summary),
        if (summary.forecast != null)
          _ForecastCard(forecast: summary.forecast!),
        _Links(household: household),
      ],
    );
  }
}

/// ( < ) ( 1.11 – 30.11 ) ( > ): steps through the periods of the household.
/// Past the current one it opens the next period, after asking.
class _PeriodSwitch extends StatelessWidget {
  const _PeriodSwitch({required this.household, required this.shown});
  final Household household;
  final Period shown;

  Future<void> _openNext(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final state = context.read<BudgetState>();
    final starts = household.current.endsOn.add(const Duration(days: 1));
    final yes = await confirmDanger(
      context,
      title: l10n.openNextPeriod,
      body: l10n.openNextConfirm(formatLongDay(starts)),
      action: l10n.openNextPeriod,
      danger: false,
    );
    if (!yes || !context.mounted) return;
    await attemptMoney(context, () async {
      final period = await state.repository.openNextPeriod(household.id);
      await state.showPeriod(period.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = AppColors.of(context);
    final state = context.read<BudgetState>();
    final periods = context.watch<BudgetState>().periods;
    final index = periods.indexWhere((p) => p.id == shown.id);
    final previous = index > 0 ? periods[index - 1] : null;
    final later = index >= 0 && index < periods.length - 1
        ? periods[index + 1]
        : null;
    // past the current period with no next one: the arrow opens it
    final canOpen =
        later == null &&
        shown.status == PeriodStatus.current &&
        household.next == null;
    final status = switch (shown.status) {
      PeriodStatus.current => l10n.currentPeriod,
      PeriodStatus.next => l10n.nextPeriod,
      PeriodStatus.closed => l10n.closedPeriod,
    };
    return Row(
      children: [
        IconButton(
          tooltip: l10n.previousPeriodTooltip,
          onPressed: previous == null
              ? null
              : () => state.showPeriod(
                  previous.id == household.current.id ? null : previous.id,
                ),
          icon: const Icon(AppIcons.chevronLeft),
        ),
        Expanded(
          child: MergeSemantics(
            child: Column(
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    formatRange(shown.startsOn, shown.endsOn),
                    style: AppType.title3.copyWith(color: c.text),
                  ),
                ),
                Text(
                  status,
                  style: AppType.caption.copyWith(color: c.textSecondary),
                ),
              ],
            ),
          ),
        ),
        IconButton(
          tooltip: canOpen ? l10n.openNextPeriod : l10n.nextPeriodTooltip,
          onPressed: later != null
              ? () => state.showPeriod(
                  later.id == household.current.id ? null : later.id,
                )
              : canOpen
              ? () => _openNext(context)
              : null,
          icon: Icon(canOpen ? AppIcons.add : AppIcons.chevronRight),
        ),
      ],
    );
  }
}

class PiggyBank extends StatefulWidget {
  const PiggyBank({super.key, required this.summary, this.expanded = false});
  final PeriodSummary summary;

  /// Start with the details shown (a past period).
  final bool expanded;

  @override
  State<PiggyBank> createState() => _PiggyBankState();
}

class _PiggyBankState extends State<PiggyBank> {
  late bool _expanded = widget.expanded;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = AppColors.of(context);
    final s = widget.summary;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _LeftToSpend(summary: s),
        const SizedBox(height: 16),
        SurfaceCard(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ValueRow(
                label: l10n.freeMoneyLabel,
                value: formatMinor(s.freeMinor),
                spokenValue: spokenMinor(s.freeMinor),
                valueColor: s.freeMinor < 0 ? c.warning : null,
                strong: true,
              ),
              ValueRow(
                label: l10n.piggyBalance,
                value: formatMinor(s.balanceMinor),
                spokenValue: spokenMinor(s.balanceMinor),
              ),
              if (_expanded) ...[
                const SizedBox(height: 8),
                Divider(color: c.borderDefault),
                const SizedBox(height: 8),
                for (final (label, minor, color) in [
                  (l10n.remainingPlans, s.remainingPlansMinor, null),
                  (l10n.plansTotal, s.plansTotalMinor, null),
                  (l10n.transfers, s.transfersMinor, null),
                  if (s.withdrawalsMinor > 0)
                    (l10n.withdrawals, s.withdrawalsMinor, null),
                  if (s.carryInMinor > 0) (l10n.carryIn, s.carryInMinor, null),
                  (l10n.spent, s.spentMinor, null),
                  if (s.estimatedSpentMinor > 0)
                    (l10n.estimatedSpent, s.estimatedSpentMinor, c.warning),
                  if (s.carryOutMinor != null)
                    (l10n.closedCarried, s.carryOutMinor!, null),
                ])
                  ValueRow(
                    label: label,
                    value: formatMinor(minor),
                    spokenValue: spokenMinor(minor),
                    valueColor: color,
                  ),
              ],
              TextButton(
                style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                onPressed: () => setState(() => _expanded = !_expanded),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Flexible(child: Text(l10n.piggyDetails)),
                    const SizedBox(width: 4),
                    AnimatedRotation(
                      turns: _expanded ? 0.5 : 0,
                      duration: AppMotion.of(context, AppMotion.d250),
                      curve: AppMotion.standard,
                      child: const Icon(AppIcons.expandMore, size: 20),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LeftToSpend extends StatelessWidget {
  const _LeftToSpend({required this.summary});
  final PeriodSummary summary;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = AppColors.of(context);
    final s = summary;
    final current = s.period.status == PeriodStatus.current;
    final planned = s.plansTotalMinor > 0;
    final over = planned && s.spentMinor > s.plansTotalMinor;
    final minor = !planned
        ? s.freeMinor
        : over
        ? s.spentMinor - s.plansTotalMinor
        : s.remainingPlansMinor;
    final days = daysLeft(s.period.endsOn);
    final label = !planned
        ? l10n.freeMoneyLabel
        : over
        ? l10n.overPlansBy
        : l10n.leftToSpend;
    final under = !current || !planned
        ? null
        : over || minor == 0
        ? l10n.daysToEnd(days)
        : l10n.perDay(days, formatShort(minor ~/ (days == 0 ? 1 : days)));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MergeSemantics(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  if (over) ...[
                    Icon(AppIcons.error, size: 16, fill: 1, color: c.danger),
                    const SizedBox(width: 4),
                  ],
                  Expanded(
                    child: Text(
                      label,
                      style: AppType.body2.copyWith(color: c.textSecondary),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Align(
                alignment: Alignment.centerLeft,
                child: HeroAmount(
                  minor,
                  color: over || minor < 0 ? c.danger : null,
                ),
              ),
              if (under != null) ...[
                const SizedBox(height: 4),
                Text(
                  under,
                  style: AppType.body2.copyWith(color: c.textSecondary),
                ),
              ],
            ],
          ),
        ),
        if (planned) ...[
          const SizedBox(height: 13),
          BudgetBar(
            fraction: s.spentMinor / s.plansTotalMinor,
            level: budgetLevel(s.spentMinor, s.plansTotalMinor),
            pace: current
                ? elapsedFraction(s.period.startsOn, s.period.endsOn)
                : null,
            thickness: 8,
            backdrop: c.background,
            semanticValue:
                '${(s.spentMinor * 100 / s.plansTotalMinor).round()}%',
          ),
          const SizedBox(height: 5),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 12,
            children: [
              Text(
                '${l10n.spent} ${formatMinor(s.spentMinor)}',
                style: AppType.caption.copyWith(color: c.textSecondary),
              ),
              Text(
                l10n.ofPlan(formatShort(s.plansTotalMinor)),
                style: AppType.caption.copyWith(color: c.textSecondary),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _MoneyButtons extends StatelessWidget {
  const _MoneyButtons({required this.summary});
  final PeriodSummary summary;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      children: [
        Expanded(
          child: AppButton(
            label: l10n.withdraw,
            kind: ButtonKind.tonal,
            size: ButtonSize.m,
            onPressed: () => moveMoney(context, summary, withdraw: true),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: AppButton(
            label: l10n.deposit,
            kind: ButtonKind.tonal,
            size: ButtonSize.m,
            onPressed: () => moveMoney(context, summary, withdraw: false),
          ),
        ),
      ],
    );
  }
}

/// The envelopes with plan, spent and left (F17, F19). Tapping one adds an
/// expense to it (F08) in the current period, or plans it in the next one.
class _Plans extends StatelessWidget {
  const _Plans({required this.summary});
  final PeriodSummary summary;

  void _editPlan(BuildContext context) =>
      _push(context, PlanEditorScreen(summary: summary));

  void _tap(BuildContext context, EnvelopeFigures e) {
    if (summary.period.status != PeriodStatus.current) {
      _editPlan(context);
      return;
    }
    openExpense(context, envelopeId: e.envelopeId);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = AppColors.of(context);
    final period = summary.period;
    final open = period.isOpen;
    final current = period.status == PeriodStatus.current;
    final free = summary.freeMinor;
    final pace = current
        ? elapsedFraction(period.startsOn, period.endsOn)
        : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          l10n.envelopes,
          link: l10n.manageShort,
          onLink: () => _push(context, const EnvelopesScreen()),
        ),
        if (open && free >= 0) ...[
          Text(
            free == 0 && summary.balanceMinor == 0 && summary.spentMinor == 0
                ? l10n.planNoMoney
                : free > 0
                ? l10n.freeToPlan(formatMinor(free))
                : l10n.everythingPlanned,
            style: AppType.body2.copyWith(color: c.textSecondary),
          ),
          const SizedBox(height: 12),
        ],
        ListCard(
          children: [
            for (final e in context.watch<BudgetState>().inOrder(summary))
              EnvelopeRow(
                color: e.envelope.displayColor,
                icon: e.envelope.displayIcon,
                name: e.archived ? '${e.name} · ${l10n.archived}' : e.name,
                spentMinor: e.spentMinor,
                planMinor: e.planMinor,
                pace: pace,
                note: [
                  if (e.recurringMinor > 0)
                    l10n.recurringInPlan(formatShort(e.recurringMinor)),
                  if (e.previousSpentMinor != null)
                    l10n.comparedToPrevious(
                      _delta(e.spentMinor, e.previousSpentMinor!),
                    ),
                ].join(' · '),
                onTap: open && !e.archived ? () => _tap(context, e) : null,
              ),
          ],
        ),
        if (open) ...[
          const SizedBox(height: 12),
          AppButton(
            key: const Key('edit-plan'),
            label: l10n.editPlan,
            kind: ButtonKind.tonal,
            size: ButtonSize.m,
            onPressed: () => _editPlan(context),
          ),
          if (current) ...[
            const SizedBox(height: 8),
            Text(
              l10n.tapEnvelopeToSpend,
              textAlign: TextAlign.center,
              style: AppType.caption.copyWith(color: c.textSecondary),
            ),
          ],
        ],
      ],
    );
  }

  /// F23: the difference to the period before, in złoty and per cent.
  static String _delta(int now, int before) {
    final diff = now - before;
    final sign = diff > 0 ? '+' : '';
    final rate = before == 0 ? 0 : (diff.abs() / before * 100).round();
    final percent = before == 0 ? '' : ' (${diff < 0 ? '−' : sign}$rate%)';
    return '$sign${formatShort(diff)}$percent';
  }
}

/// Who has how much in the piggy bank (F33); a negative share is marked.
class SharesCard extends StatelessWidget {
  const SharesCard({super.key, required this.summary});
  final PeriodSummary summary;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = AppColors.of(context);
    final negative = summary.shares.any((s) => s.shareMinor < 0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(l10n.shares),
        SurfaceCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final s in summary.shares)
                ValueRow(
                  label: s.member ? s.name : '${s.name} · ${l10n.formerMember}',
                  value: formatMinor(s.shareMinor),
                  spokenValue: spokenMinor(s.shareMinor),
                  valueColor: s.shareMinor < 0 ? c.danger : null,
                ),
              if (summary.nobodyLeftMinor > 0)
                ValueRow(
                  label: l10n.nobodysMoney,
                  value: formatMinor(summary.nobodyLeftMinor),
                  spokenValue: spokenMinor(summary.nobodyLeftMinor),
                ),
              if (negative) FieldError(l10n.negativeShareHint),
              if (summary.period.isOpen &&
                  summary.shares.where((s) => s.member).length > 1) ...[
                const SizedBox(height: 8),
                Text(
                  l10n.leftoverHint(formatLongDay(summary.period.endsOn)),
                  style: AppType.caption.copyWith(color: c.textSecondary),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _ForecastCard extends StatelessWidget {
  const _ForecastCard({required this.forecast});
  final Forecast forecast;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = AppColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(l10n.forecast),
        SurfaceCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ValueRow(
                label: l10n.forecastSpent,
                value: formatMinor(forecast.projectedSpentMinor),
                spokenValue: spokenMinor(forecast.projectedSpentMinor),
              ),
              ValueRow(
                label: l10n.forecastRecurring,
                value: formatMinor(forecast.recurringMinor),
                spokenValue: spokenMinor(forecast.recurringMinor),
              ),
              ValueRow(
                label: l10n.forecastBalance,
                value: formatMinor(forecast.projectedBalanceMinor),
                spokenValue: spokenMinor(forecast.projectedBalanceMinor),
                strong: true,
                valueColor: forecast.projectedBalanceMinor < 0
                    ? c.danger
                    : null,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Links extends StatelessWidget {
  const _Links({required this.household});
  final Household household;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(l10n.household),
        RowGroup(
          children: [
            SettingsRow(
              icon: AppIcons.group,
              title: l10n.members,
              value: '${household.memberCount}',
              onTap: () => _push(context, const MembersScreen()),
            ),
            SettingsRow(
              icon: AppIcons.calendarToday,
              title: l10n.periods,
              onTap: () => _push(context, PeriodsScreen(household: household)),
            ),
            SettingsRow(
              icon: AppIcons.history,
              title: l10n.changeLog,
              onTap: () => _push(context, LogScreen(household: household)),
            ),
            SettingsRow(
              icon: AppIcons.settings,
              title: l10n.householdSettings,
              onTap: () =>
                  _push(context, HouseholdSettingsScreen(household: household)),
            ),
          ],
        ),
      ],
    );
  }
}
