import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../state/budget_state.dart';
import '../../theme/app_theme.dart';
import '../../theme/envelope_visuals.dart';
import '../../util/amounts.dart';
import '../../util/dates.dart';
import '../../util/haptics.dart';
import '../../util/money_format.dart';
import '../../util/money_steps.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_sheet.dart';
import '../../widgets/category_tile.dart';
import '../../widgets/date_field.dart';
import '../../widgets/labeled_field.dart';
import '../../widgets/messages.dart';
import '../../widgets/pill_chip.dart';
import '../../widgets/remote_data.dart';
import '../../widgets/screen_header.dart';
import '../../widgets/select_field.dart';
import '../../widgets/settings_row.dart';
import '../../widgets/surface_card.dart';
import '../../widgets/toggle_switch.dart';

/// The recurring rules (F25-F27): incomes into the wallet, transfers into
/// households, expenses of households. They run on their own at the app
/// start; "Zastosuj" applies the next one early.
class RecurringRulesScreen extends StatelessWidget {
  const RecurringRulesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = AppColors.of(context);
    final state = context.watch<BudgetState>();
    return TabPage(
      title: l10n.recurringTab,
      onRefresh: state.refresh,
      children: [
        RemoteData<List<RecurringRule>>(
          inList: true,
          version: state.version,
          load: () => state.repository.recurringRules(),
          builder: (context, rules) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                rules.isEmpty ? l10n.recurringEmptyIntro : l10n.recurringIntro,
                style: AppType.body2.copyWith(color: c.textSecondary),
              ),
              for (final kind in RuleKind.values) ...[
                SectionHeader(_heading(l10n, kind)),
                for (final r in rules.where((r) => r.kind == kind))
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _RuleRow(rule: r, rules: rules),
                  ),
                if (!rules.any((r) => r.kind == kind)) _KindHint(kind: kind),
              ],
              const SizedBox(height: 24),
              if (rules.any(
                (r) =>
                    r.kind == RuleKind.expense &&
                    r.householdId == state.household?.id,
              )) ...[
                AppButton(
                  label: l10n.applyAllExpenses(state.household!.name),
                  kind: ButtonKind.secondary,
                  size: ButtonSize.m,
                  onPressed: () => _applyAll(context),
                ),
                const SizedBox(height: 8),
              ],
              if (rules.isNotEmpty)
                AppButton(
                  label: l10n.addRule,
                  icon: AppIcons.add,
                  kind: ButtonKind.tonal,
                  size: ButtonSize.m,
                  onPressed: () => showRuleSheet(context),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _applyAll(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final state = context.read<BudgetState>();
    final messenger = ScaffoldMessenger.of(context);
    ({int applied, int todo})? result;
    final ok = await attemptMoney(
      context,
      () async => result = await state.change(
        (repo) => repo.applyAllRules(state.household!.id),
      ),
    );
    if (!ok || result == null) return;
    final (:applied, :todo) = result!;
    showMessage(
      messenger,
      todo > 0
          ? l10n.appliedCountTodo(applied, todo)
          : applied > 0
          ? l10n.appliedCount(applied)
          : l10n.appliedNothing,
    );
  }

  String _heading(AppLocalizations l10n, RuleKind kind) => switch (kind) {
    RuleKind.income => l10n.rulesIncomes,
    RuleKind.transfer => l10n.rulesTransfers,
    RuleKind.expense => l10n.rulesExpenses,
  };
}

String scheduleLabel(AppLocalizations l10n, RecurringRule r) =>
    r.frequency == RuleFrequency.monthly
    ? l10n.monthlyOnDay(r.dayOfMonth ?? 1)
    : l10n.everyWeeksFrom(
        r.everyWeeks ?? 1,
        formatDay(r.anchorOn ?? r.startsOn ?? DateTime.now()),
      );

(IconData, Color) _look(RuleKind kind, AppColors c) => switch (kind) {
  RuleKind.income => (AppIcons.arrowDownward, c.positive),
  RuleKind.transfer => (AppIcons.swapHoriz, c.data),
  RuleKind.expense => (AppIcons.receiptLong, c.textSecondary),
};

class _KindHint extends StatelessWidget {
  const _KindHint({required this.kind});
  final RuleKind kind;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = AppColors.of(context);
    final (icon, color) = _look(kind, c);
    final hint = switch (kind) {
      RuleKind.income => l10n.rulesIncomesHint,
      RuleKind.transfer => l10n.rulesTransfersHint,
      RuleKind.expense => l10n.rulesExpensesHint,
    };
    return SurfaceCard(
      onTap: () => showRuleSheet(context, kind: kind),
      child: Row(
        children: [
          CategoryTile(color: color, icon: icon),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              hint,
              style: AppType.body2.copyWith(color: c.textSecondary),
            ),
          ),
          const SizedBox(width: 12),
          const Icon(AppIcons.add),
        ],
      ),
    );
  }
}

class _RuleRow extends StatelessWidget {
  const _RuleRow({required this.rule, required this.rules});
  final RecurringRule rule;

  /// All the rules, for the income a transfer follows.
  final List<RecurringRule> rules;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = AppColors.of(context);
    final state = context.read<BudgetState>();
    final household = state.households
        .where((h) => h.id == rule.householdId)
        .firstOrNull;
    final income = rule.followsIncome
        ? rules.where((r) => r.id == rule.incomeRuleId).firstOrNull
        : null;
    final envelope = rule.envelopeId == null
        ? null
        : state.envelopeById(rule.envelopeId!);
    final (kindIcon, kindColor) = _look(rule.kind, c);
    final sign = switch (rule.kind) {
      RuleKind.income => formatIn(rule.amountMinor),
      RuleKind.transfer => formatMinor(rule.amountMinor),
      RuleKind.expense => formatOut(rule.amountMinor),
    };
    return SurfaceCard(
      outline: rule.estimated ? CardOutline.estimate : CardOutline.normal,
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: () => showRuleSheet(context, existing: rule),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CategoryTile(
                    color: envelope?.displayColor ?? kindColor,
                    icon: envelope?.displayIcon ?? kindIcon,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Opacity(
                      opacity: rule.active ? 1 : 0.64,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            rule.name,
                            style: AppType.body1Strong.copyWith(color: c.text),
                          ),
                          Text(
                            rule.followsIncome
                                ? l10n.wholeIncomeOf(income?.name ?? '')
                                : sign,
                            style: AppType.amount1.copyWith(
                              color: rule.kind == RuleKind.income
                                  ? c.positive
                                  : c.text,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            [
                              if (!rule.followsIncome)
                                scheduleLabel(l10n, rule),
                              if (household != null) household.name,
                              if (rule.estimated) l10n.estimated,
                              if (rule.toNextPeriod) l10n.toNextPeriod,
                              if (rule.nextOn != null)
                                l10n.ruleNext(formatDay(rule.nextOn!)),
                            ].join(' · '),
                            style: AppType.caption.copyWith(
                              color: c.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Row(
              children: [
                // it goes when its income goes
                if (!rule.followsIncome)
                  SmallButton(
                    label: l10n.applyNow,
                    onPressed: rule.active
                        ? () => applyRuleNow(context, rule)
                        : null,
                  ),
                const Spacer(),
                ToggleSwitch(
                  value: rule.active,
                  semanticLabel: rule.name,
                  onChanged: (v) => attemptMoney(
                    context,
                    () => state.change(
                      (repo) => repo.saveRule(rule.copyWith(active: v)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Applies the next occurrence of a rule now (F25, F26) and says what came
/// of it: made, sent to the to-do list, or nothing left in this period.
Future<void> applyRuleNow(BuildContext context, RecurringRule rule) async {
  final l10n = AppLocalizations.of(context);
  final state = context.read<BudgetState>();
  final messenger = ScaffoldMessenger.of(context);
  final next = rule.nextOn;
  final periodEnd = state.households
      .where((h) => h.id == rule.householdId)
      .firstOrNull
      ?.current
      .endsOn;
  if (next == null ||
      (rule.kind == RuleKind.expense &&
          periodEnd != null &&
          next.isAfter(periodEnd))) {
    showMessage(messenger, l10n.appliedNothing);
    return;
  }
  final day = formatLongDay(next);
  final int? amount;
  if (rule.estimated) {
    amount = await askAmount(
      context,
      title: l10n.applyNow,
      message: l10n.applyEstimateOn(day),
      initialMinor: rule.amountMinor,
    );
  } else if (next.isAfter(DateTime.now())) {
    final early = await confirmDanger(
      context,
      title: l10n.applyEarlyTitle,
      body: l10n.applyEarly(rule.name, day, formatExact(rule.amountMinor)),
      action: l10n.add,
      danger: false,
    );
    amount = early ? rule.amountMinor : null;
  } else {
    amount = rule.amountMinor;
  }
  if (amount == null || !context.mounted) return;
  ({int applied, int todo})? result;
  final ok = await attemptMoney(
    context,
    () async => result = await state.change(
      (repo) =>
          repo.applyRule(rule.id!, amountMinor: rule.estimated ? amount : null),
    ),
  );
  if (!ok || result == null) return;
  final message = result!.applied > 0
      ? l10n.appliedDone
      : result!.todo > 0
      ? l10n.appliedToTodo
      : l10n.appliedNothing;
  showMessage(messenger, message);
}

Future<void> showRuleSheet(
  BuildContext context, {
  RecurringRule? existing,
  RuleKind kind = RuleKind.expense,
}) => showAppSheet<void>(
  context,
  title: existing == null
      ? AppLocalizations.of(context).addRule
      : AppLocalizations.of(context).editRule,
  builder: (_) => _RuleSheet(existing: existing, kind: kind),
);

class _RuleSheet extends StatefulWidget {
  const _RuleSheet({this.existing, required this.kind});
  final RecurringRule? existing;
  final RuleKind kind;

  @override
  State<_RuleSheet> createState() => _RuleSheetState();
}

class _RuleSheetState extends State<_RuleSheet> {
  late RuleKind _kind = widget.existing?.kind ?? widget.kind;
  late final _name = TextEditingController(text: widget.existing?.name ?? '');
  late final _amount = TextEditingController(
    text: widget.existing == null
        ? ''
        : amountText(widget.existing!.amountMinor / 100),
  );
  late bool _estimated = widget.existing?.estimated ?? false;
  late RuleFrequency _frequency =
      widget.existing?.frequency ?? RuleFrequency.monthly;
  late int _day = widget.existing?.dayOfMonth ?? DateTime.now().day;
  late int _weeks = widget.existing?.everyWeeks ?? 1;
  late DateTime _anchor = widget.existing?.anchorOn ?? DateTime.now();
  late bool _toNext = widget.existing?.toNextPeriod ?? false;

  /// A transfer that moves the whole of each income of this rule.
  late String? _incomeRuleId = widget.existing?.incomeRuleId;
  String? _householdId;
  String? _envelopeId;
  bool _saving = false;
  String? _nameError;
  String? _amountError;
  String? _envelopeError;

  @override
  void initState() {
    super.initState();
    final state = context.read<BudgetState>();
    _householdId = widget.existing?.householdId ?? state.household?.id;
    _envelopeId = widget.existing?.envelopeId;
  }

  @override
  void dispose() {
    _name.dispose();
    _amount.dispose();
    super.dispose();
  }

  bool get _follows => _kind == RuleKind.transfer && _incomeRuleId != null;

  Future<void> _save(List<RecurringRule> incomes) async {
    // a transfer that follows an income takes its amount and schedule
    final income = _follows
        ? incomes.where((r) => r.id == _incomeRuleId).firstOrNull
        : null;
    if (_follows && income == null) return;
    if (_name.text.trim().isEmpty && income != null) {
      _name.text = income.name;
    }
    final l10n = AppLocalizations.of(context);
    setState(() {
      _nameError = _name.text.trim().isEmpty ? l10n.enterName : null;
      _amountError = income == null ? amountProblem(l10n, _amount.text) : null;
      _envelopeError = _kind == RuleKind.expense && _envelopeId == null
          ? l10n.chooseEnvelope
          : null;
    });
    if ((_nameError ?? _amountError ?? _envelopeError) != null) {
      Haptics.error();
      return;
    }
    final minor = income?.amountMinor ?? parseMinor(_amount.text)!;
    setState(() => _saving = true);
    final state = context.read<BudgetState>();
    final rule = RecurringRule(
      id: widget.existing?.id,
      kind: _kind,
      householdId: _kind == RuleKind.income ? null : _householdId,
      envelopeId: _kind == RuleKind.expense ? _envelopeId : null,
      name: _name.text.trim(),
      amountMinor: minor,
      estimated: _kind != RuleKind.transfer && _estimated,
      frequency: _frequency,
      dayOfMonth: _day,
      everyWeeks: _weeks,
      anchorOn: _frequency == RuleFrequency.weeks ? _anchor : null,
      startsOn: widget.existing?.startsOn,
      toNextPeriod: _toNext,
      incomeRuleId: _follows ? _incomeRuleId : null,
      active: widget.existing?.active ?? true,
    );
    final ok = await attemptMoney(context, () async {
      await state.repository.saveRule(rule);
      await state.syncNow();
    });
    if (!mounted) return;
    if (ok) {
      Haptics.success();
      Navigator.of(context).pop();
    } else {
      setState(() => _saving = false);
    }
  }

  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context);
    final state = context.read<BudgetState>();
    final yes = await confirmDanger(
      context,
      title: l10n.deleteRuleTitle,
      body: widget.existing!.kind == RuleKind.income
          ? l10n.deleteIncomeRuleConfirm
          : l10n.deleteRuleConfirm,
      action: l10n.deleteRule,
    );
    if (!yes || !mounted) return;
    final navigator = Navigator.of(context);
    final ok = await attemptMoney(
      context,
      () => state.change((repo) => repo.deleteRule(widget.existing!.id!)),
    );
    if (ok) navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<BudgetState>();
    return RemoteData<List<RecurringRule>>(
      inList: true,
      version: state.version,
      load: () => state.repository.recurringRules(),
      builder: (context, all) => _form(context, [
        for (final r in all)
          if (r.kind == RuleKind.income) r,
      ]),
    );
  }

  Widget _form(BuildContext context, List<RecurringRule> incomes) {
    final l10n = AppLocalizations.of(context);
    final c = AppColors.of(context);
    final state = context.watch<BudgetState>();
    final isNew = widget.existing == null;
    final follows = _follows;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (isNew) ...[
          SegmentedPills<RuleKind>(
            options: [
              (RuleKind.income, l10n.ruleIncome),
              (RuleKind.transfer, l10n.ruleTransfer),
              (RuleKind.expense, l10n.ruleExpense),
            ],
            selected: _kind,
            onSheet: true,
            onChanged: (k) => setState(() => _kind = k),
          ),
          const SizedBox(height: 16),
        ],
        LabeledField(
          label: l10n.name,
          controller: _name,
          errorText: _nameError,
          onSheet: true,
          onChanged: (_) => setState(() => _nameError = null),
        ),
        if (_kind == RuleKind.transfer && incomes.isNotEmpty) ...[
          const SizedBox(height: 16),
          FieldLabel(l10n.transferHowMuch),
          ChipWrap(
            children: [
              PillChip(
                label: l10n.fixedAmount,
                selected: !follows,
                onTap: () => setState(() => _incomeRuleId = null),
              ),
              for (final r in incomes)
                PillChip(
                  label: l10n.wholeIncomeOf(r.name),
                  selected: _incomeRuleId == r.id,
                  onTap: () => setState(() => _incomeRuleId = r.id),
                ),
            ],
          ),
          if (follows) ...[
            const SizedBox(height: 4),
            Text(
              l10n.wholeIncomeHint,
              style: AppType.caption.copyWith(color: c.textSecondary),
            ),
          ],
        ],
        if (!follows) ...[
          const SizedBox(height: 16),
          LabeledField(
            label: l10n.amount,
            controller: _amount,
            errorText: _amountError,
            onSheet: true,
            hint: '0,00',
            suffixText: 'zł',
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (_) => setState(() => _amountError = null),
          ),
        ],
        if (_kind != RuleKind.income) ...[
          const SizedBox(height: 16),
          FieldLabel(l10n.household),
          ChipWrap(
            children: [
              for (final h in state.households)
                PillChip(
                  label: h.name,
                  selected: _householdId == h.id,
                  onTap: () => setState(() {
                    _householdId = h.id;
                    _envelopeId = null;
                  }),
                ),
            ],
          ),
        ],
        if (_kind == RuleKind.expense && _householdId != null) ...[
          const SizedBox(height: 16),
          FieldLabel(l10n.envelope),
          RemoteData<List<Envelope>>(
            inList: true,
            version: _householdId,
            load: () => state.repository.envelopes(_householdId!),
            builder: (context, envelopes) => ChipWrap(
              children: [
                for (final e in envelopes.where((e) => !e.archived))
                  PillChip(
                    label: e.name,
                    selected: _envelopeId == e.id,
                    onTap: () => setState(() {
                      _envelopeId = e.id;
                      _envelopeError = null;
                    }),
                  ),
              ],
            ),
          ),
          if (_envelopeError != null) FieldError(_envelopeError!),
        ],
        if (!follows) ...[
          const SizedBox(height: 16),
          FieldLabel(l10n.frequency),
          const SizedBox(height: 8),
          SegmentedPills<RuleFrequency>(
            options: [
              (RuleFrequency.monthly, l10n.monthly),
              (RuleFrequency.weeks, l10n.weekly),
            ],
            selected: _frequency,
            onSheet: true,
            onChanged: (f) => setState(() => _frequency = f),
          ),
          const SizedBox(height: 16),
          if (_frequency == RuleFrequency.monthly)
            SelectField<int>(
              label: l10n.ruleDay,
              value: _day,
              onSheet: true,
              options: [
                for (var d = 1; d <= 31; d++) (d, l10n.monthlyOnDay(d)),
              ],
              onChanged: (d) => setState(() => _day = d),
            )
          else ...[
            SelectField<int>(
              label: l10n.frequency,
              value: _weeks,
              onSheet: true,
              options: [
                for (var w = 1; w <= 8; w++) (w, l10n.cycleEveryWeeks(w)),
              ],
              onChanged: (w) => setState(() => _weeks = w),
            ),
            const SizedBox(height: 16),
            DateField(
              label: l10n.ruleStart,
              value: _anchor,
              firstDate: DateTime(2000),
              lastDate: DateTime(2100),
              onSheet: true,
              onChanged: (day) => setState(() => _anchor = day),
            ),
          ],
        ],
        const SizedBox(height: 8),
        if (_kind != RuleKind.transfer)
          SheetToggle(
            label: _kind == RuleKind.income
                ? l10n.estimatedIncomeRule
                : l10n.estimatedExpenseRule,
            value: _estimated,
            onChanged: (v) => setState(() => _estimated = v),
          )
        else
          SheetToggle(
            label: l10n.toNextPeriodHint,
            value: _toNext,
            onChanged: (v) => setState(() => _toNext = v),
          ),
        const SizedBox(height: 16),
        AppButton(
          label: l10n.save,
          busy: _saving,
          raised: true,
          onPressed: () => _save(incomes),
        ),
        if (!isNew &&
            widget.existing!.active &&
            !widget.existing!.followsIncome) ...[
          const SizedBox(height: 8),
          AppButton(
            label: l10n.applyNow,
            kind: ButtonKind.tonal,
            raised: true,
            onPressed: _saving
                ? null
                : () async {
                    final navigator = Navigator.of(context);
                    await applyRuleNow(context, widget.existing!);
                    navigator.pop();
                  },
          ),
        ],
        if (!isNew) ...[
          const SizedBox(height: 8),
          AppButton(
            label: l10n.deleteRule,
            kind: ButtonKind.dangerText,
            onPressed: _saving ? null : _delete,
          ),
        ],
      ],
    );
  }
}
