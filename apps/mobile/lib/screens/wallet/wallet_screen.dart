import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../state/budget_state.dart';
import '../../theme/app_theme.dart';
import '../../util/amounts.dart';
import '../../util/dates.dart';
import '../../util/haptics.dart';
import '../../util/money_format.dart';
import '../../util/money_steps.dart';
import '../../widgets/amount_text.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/app_sheet.dart';
import '../../widgets/date_field.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/labeled_field.dart';
import '../../widgets/messages.dart';
import '../../widgets/remote_data.dart';
import '../../widgets/screen_header.dart';
import '../../widgets/settings_row.dart';
import '../../widgets/transaction_row.dart';

/// The private wallet (F31): what the user can still hand out to
/// households. Its history has the incomes, transfers and withdrawals (F10).
class WalletScreen extends StatelessWidget {
  const WalletScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = AppColors.of(context);
    final state = context.watch<BudgetState>();
    final wallet = state.wallet;
    return AppScaffold(
      topBar: FormTopBar(title: l10n.wallet),
      actions: [
        AppButton(
          label: l10n.addIncome,
          icon: AppIcons.add,
          onPressed: () => showIncomeSheet(context),
        ),
      ],
      body: ListView(
        padding: pagePadding(context, actions: true),
        children: [
          Text(
            l10n.walletBalance,
            style: AppType.body2.copyWith(color: c.textSecondary),
          ),
          const SizedBox(height: 4),
          Align(
            alignment: Alignment.centerLeft,
            child: HeroAmount(
              wallet.balanceMinor,
              color: wallet.negative ? c.danger : null,
            ),
          ),
          if (wallet.unconfirmedMinor > 0) ...[
            const SizedBox(height: 4),
            Text(
              l10n.walletUnconfirmed(formatMinor(wallet.unconfirmedMinor)),
              style: AppType.body2.copyWith(color: c.warning),
            ),
          ],
          if (wallet.negative) ...[
            const SizedBox(height: 16),
            NoticeBanner(
              tone: NoticeTone.danger,
              title: l10n.walletNegativeHint,
            ),
          ],
          const SizedBox(height: 24),
          RemoteData<List<WalletEntry>>(
            inList: true,
            version: state.version,
            load: () => state.repository.walletEntries(),
            builder: (context, entries) => entries.isEmpty
                ? EmptyState(
                    icon: AppIcons.accountBalanceWallet,
                    title: l10n.walletEmptyTitle,
                    body: l10n.walletEmpty,
                  )
                : ListCard(
                    children: [
                      for (final e in entries)
                        TransactionRow(
                          color: e.isIn && !_planned(e)
                              ? c.positive
                              : c.textSecondary,
                          icon: switch (e.kind) {
                            WalletEntryKind.income => AppIcons.arrowDownward,
                            _ => AppIcons.swapHoriz,
                          },
                          title: _title(l10n, e),
                          details: [
                            if (_planned(e)) l10n.plannedIncome,
                            if (e.estimated) l10n.estimated,
                          ].join(' · '),
                          meta: formatDay(e.onDate),
                          amount: e.isIn
                              ? formatIn(e.amountMinor)
                              : formatOut(e.amountMinor),
                          spokenAmount:
                              '${e.isIn ? 'plus' : 'minus'} ${spokenMinor(e.amountMinor)}',
                          planned: _planned(e),
                          tone: e.estimated
                              ? AmountTone.estimate
                              : e.isIn && !_planned(e)
                              ? AmountTone.income
                              : AmountTone.normal,
                          onTap: e.kind == WalletEntryKind.income
                              ? () => showIncomeSheet(context, existing: e)
                              : null,
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  static bool _planned(WalletEntry e) =>
      e.kind == WalletEntryKind.income && e.onDate.isAfter(DateTime.now());

  String _title(AppLocalizations l10n, WalletEntry e) => switch (e.kind) {
    WalletEntryKind.income => e.note ?? l10n.income,
    WalletEntryKind.transfer => l10n.transferTo(e.householdName ?? ''),
    WalletEntryKind.withdrawal => l10n.withdrawalFrom(e.householdName ?? ''),
    WalletEntryKind.giveBack => l10n.returnedFrom(e.householdName ?? ''),
  };
}

/// Adds an income, or corrects (and deletes) one (F25).
Future<void> showIncomeSheet(BuildContext context, {WalletEntry? existing}) =>
    showAppSheet<void>(
      context,
      title: existing == null
          ? AppLocalizations.of(context).addIncome
          : AppLocalizations.of(context).editIncome,
      builder: (_) => _IncomeSheet(existing: existing),
    );

class _IncomeSheet extends StatefulWidget {
  const _IncomeSheet({this.existing});
  final WalletEntry? existing;

  @override
  State<_IncomeSheet> createState() => _IncomeSheetState();
}

class _IncomeSheetState extends State<_IncomeSheet> {
  final _amount = TextEditingController();
  final _note = TextEditingController();
  DateTime _onDate = DateTime.now();
  bool _estimated = false;

  /// A new income can come every month on its day (a recurring rule, F25).
  bool _recurring = false;
  bool _saving = false;
  String? _amountError;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    if (e != null) {
      _amount.text = amountText(e.amountMinor / 100);
      _note.text = e.note ?? '';
      _onDate = e.onDate;
      _estimated = e.estimated;
    }
  }

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final problem = amountProblem(AppLocalizations.of(context), _amount.text);
    setState(() => _amountError = problem);
    if (problem != null) {
      Haptics.error();
      return;
    }
    final minor = parseMinor(_amount.text)!;
    setState(() => _saving = true);
    final state = context.read<BudgetState>();
    final note = _note.text.trim().isEmpty ? null : _note.text.trim();
    final existing = widget.existing;
    final ok = existing == null && _recurring
        ? await attemptMoney(context, () async {
            await state.repository.saveRule(
              RecurringRule(
                kind: RuleKind.income,
                name: note ?? AppLocalizations.of(context).recurringIncomeName,
                amountMinor: minor,
                estimated: _estimated,
                dayOfMonth: _onDate.day,
                startsOn: _onDate,
              ),
            );
            // the rule adds the income of its day at the app start: run it now
            await state.syncNow();
          })
        : existing == null
        ? await attemptMoney(
            context,
            () => state.repository.addIncome(
              amountMinor: minor,
              onDate: _onDate,
              note: note,
              estimated: _estimated,
            ),
          )
        : await sendWithCorrection(
            context,
            state.households,
            (correction) => state.repository.updateIncome(
              existing,
              amountMinor: minor,
              onDate: _onDate,
              note: note,
              estimated: _estimated,
              correction: correction,
            ),
          );
    if (!mounted) return;
    if (ok) {
      Haptics.success();
      await state.refresh();
      if (mounted) Navigator.of(context).pop();
    } else {
      setState(() => _saving = false);
    }
  }

  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context);
    final state = context.read<BudgetState>();
    final existing = widget.existing!;
    final yes = await confirmDanger(
      context,
      title: l10n.deleteIncomeTitle,
      body: l10n.deleteIncomeConfirm(formatExact(existing.amountMinor)),
      action: l10n.deleteIncome,
    );
    if (!yes || !mounted) return;
    final ok = await sendWithCorrection(
      context,
      state.households,
      (correction) =>
          state.repository.removeIncome(existing.id, correction: correction),
    );
    if (!ok || !mounted) return;
    await state.refresh();
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LabeledField(
          label: l10n.amount,
          controller: _amount,
          autofocus: true,
          onSheet: true,
          hint: '0,00',
          suffixText: 'zł',
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          errorText: _amountError,
          onChanged: (_) => setState(() => _amountError = null),
        ),
        const SizedBox(height: 16),
        DateField(
          label: l10n.date,
          value: _onDate,
          firstDate: DateTime(2000),
          lastDate: DateTime(2100),
          onSheet: true,
          onChanged: (day) => setState(() => _onDate = day),
        ),
        const SizedBox(height: 16),
        LabeledField(
          label: l10n.descriptionOptional,
          controller: _note,
          onSheet: true,
        ),
        const SizedBox(height: 8),
        SheetToggle(
          label: l10n.estimatedIncome,
          value: _estimated,
          onChanged: (v) => setState(() => _estimated = v),
        ),
        if (widget.existing == null)
          SheetToggle(
            label: _recurring
                ? l10n.recurringIncomeOn(_onDate.day)
                : l10n.recurringIncome,
            value: _recurring,
            onChanged: (v) => setState(() => _recurring = v),
          ),
        const SizedBox(height: 16),
        AppButton(
          label: l10n.save,
          busy: _saving,
          raised: true,
          onPressed: _save,
        ),
        if (widget.existing != null) ...[
          const SizedBox(height: 8),
          AppButton(
            label: l10n.deleteIncome,
            kind: ButtonKind.dangerText,
            onPressed: _saving ? null : _delete,
          ),
        ],
      ],
    );
  }
}
