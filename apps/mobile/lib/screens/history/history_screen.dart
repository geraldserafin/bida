import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../state/budget_state.dart';
import '../../theme/app_theme.dart';
import '../../theme/envelope_visuals.dart';
import '../../util/dates.dart';
import '../../util/money_format.dart';
import '../../widgets/amount_text.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_sheet.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/labeled_field.dart';
import '../../widgets/pill_chip.dart';
import '../../widgets/remote_data.dart';
import '../../widgets/screen_header.dart';
import '../../widgets/settings_row.dart';
import '../../widgets/transaction_row.dart';
import '../add_expense/add_expense_screen.dart';

/// The filters of the history; null is "any".
@immutable
class HistoryFilters {
  const HistoryFilters({this.envelopeId, this.authorId, this.forWhom});
  final String? envelopeId;
  final String? authorId;

  /// 'shared' or a user id.
  final String? forWhom;

  int get count => [envelopeId, authorId, forWhom].nonNulls.length;

  @override
  bool operator ==(Object other) =>
      other is HistoryFilters &&
      other.envelopeId == envelopeId &&
      other.authorId == authorId &&
      other.forWhom == forWhom;

  @override
  int get hashCode => Object.hash(envelopeId, authorId, forWhom);
}

/// The expenses of the household on screen (F10): newest first, a day at a
/// time, with the period chosen at the top and the rest of the filters
/// (envelope, author, for whom) one tap away. The wallet has its own history.
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  bool _wholeHistory = false;
  HistoryFilters _filters = const HistoryFilters();
  String? _householdId;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final id = context.watch<BudgetState>().household?.id;
    if (id == _householdId) return;
    _householdId = id;
    _filters = const HistoryFilters();
  }

  Future<void> _chooseFilters() async {
    final chosen = await showAppSheet<HistoryFilters>(
      context,
      title: AppLocalizations.of(context).filters,
      builder: (_) => _FilterSheet(initial: _filters),
    );
    if (chosen != null) setState(() => _filters = chosen);
  }

  void _clearFilters() => setState(() => _filters = const HistoryFilters());

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = AppColors.of(context);
    final state = context.watch<BudgetState>();
    final household = state.household;
    if (household == null) return const SizedBox.shrink();
    final period = household.current;
    return TabPage(
      title: l10n.history,
      onRefresh: state.refresh,
      actions: [
        IconButton(
          tooltip: _filters.count == 0
              ? l10n.filters
              : l10n.filtersActive(_filters.count),
          style: _filters.count == 0
              ? null
              : IconButton.styleFrom(backgroundColor: c.primaryContainer),
          icon: Icon(
            AppIcons.tune,
            color: _filters.count == 0 ? c.text : c.onPrimaryContainer,
          ),
          onPressed: _chooseFilters,
        ),
      ],
      children: [
        Text(
          household.name,
          style: AppType.body2.copyWith(color: c.textSecondary),
        ),
        const SizedBox(height: 16),
        SegmentedPills<bool>(
          options: [(false, l10n.thisPeriod), (true, l10n.allPeriods)],
          selected: _wholeHistory,
          onChanged: (v) => setState(() => _wholeHistory = v),
        ),
        if (_filters.count > 0)
          Row(
            children: [
              Expanded(
                child: Text(
                  _describe(l10n, state, _filters),
                  style: AppType.caption.copyWith(color: c.textSecondary),
                ),
              ),
              TextButton(
                style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                onPressed: _clearFilters,
                child: Text(l10n.clearFilters),
              ),
            ],
          ),
        const SizedBox(height: 16),
        RemoteData<List<Expense>>(
          inList: true,
          version: Object.hash(
            state.version,
            household.id,
            _wholeHistory,
            _filters,
            period.id,
          ),
          load: () => state.repository.expenses(
            householdId: household.id,
            periodId: _wholeHistory ? null : period.id,
            envelopeId: _filters.envelopeId,
            authorId: _filters.authorId,
            forWhom: _filters.forWhom,
          ),
          builder: (context, expenses) {
            if (expenses.isEmpty) {
              return _filters.count > 0
                  ? EmptyState(
                      icon: AppIcons.receiptLong,
                      title: l10n.historyNoMatchTitle,
                      body: l10n.historyNoMatchBody,
                      action: l10n.noFilters,
                      onAction: _clearFilters,
                    )
                  : EmptyState(
                      icon: AppIcons.receiptLong,
                      title: _wholeHistory
                          ? l10n.historyEmptyTitle
                          : l10n.noExpensesInPeriod,
                      body: l10n.historyEmptyBody,
                      action: l10n.addExpense,
                      onAction: () => openExpense(context),
                    );
            }
            final total = expenses.fold(0, (sum, x) => sum + x.amountMinor);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.spent,
                  style: AppType.body2.copyWith(color: c.textSecondary),
                ),
                const SizedBox(height: 4),
                Align(
                  alignment: Alignment.centerLeft,
                  child: HeroAmount(total),
                ),
                const SizedBox(height: 4),
                Text(
                  [
                    if (!_wholeHistory)
                      formatRange(period.startsOn, period.endsOn),
                    l10n.expensesCount(expenses.length),
                  ].join(' · '),
                  style: AppType.body2.copyWith(color: c.textSecondary),
                ),
                const SizedBox(height: 16),
                for (final day in _byDay(expenses))
                  _DayGroup(day: day.$1, expenses: day.$2),
              ],
            );
          },
        ),
      ],
    );
  }

  /// "Jedzenie · Ann · wspólne": the filters in words.
  static String _describe(
    AppLocalizations l10n,
    BudgetState state,
    HistoryFilters f,
  ) {
    String? member(String? id) =>
        state.members.where((m) => m.userId == id).firstOrNull?.displayName;
    return [
      if (f.envelopeId != null) state.envelopeById(f.envelopeId!)?.name ?? '',
      if (f.authorId != null) l10n.byAuthor(member(f.authorId) ?? ''),
      if (f.forWhom == 'shared') l10n.forWhomShared,
      if (f.forWhom != null && f.forWhom != 'shared')
        l10n.forMember(member(f.forWhom) ?? ''),
    ].where((s) => s.isNotEmpty).join(' · ');
  }

  /// Newest first, as they come, grouped by the day they were spent on.
  static List<(DateTime, List<Expense>)> _byDay(List<Expense> expenses) {
    final days = <(DateTime, List<Expense>)>[];
    for (final x in expenses) {
      final local = x.spentAt.toLocal();
      final day = DateTime(local.year, local.month, local.day);
      if (days.isEmpty || days.last.$1 != day) days.add((day, []));
      days.last.$2.add(x);
    }
    return days;
  }
}

/// One day: its name and total, then its expenses in one card.
class _DayGroup extends StatelessWidget {
  const _DayGroup({required this.day, required this.expenses});
  final DateTime day;
  final List<Expense> expenses;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = AppColors.of(context);
    final name = dayHeader(day, today: l10n.today, yesterday: l10n.yesterday);
    final total = expenses.fold(0, (sum, x) => sum + x.amountMinor);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          label: '$name, ${l10n.spentAmount(spokenMinor(total))}',
          excludeSemantics: true,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 40),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    name,
                    style: AppType.label2.copyWith(color: c.textSecondary),
                  ),
                ),
                Text(
                  formatOut(total),
                  style: AppType.amount2.copyWith(color: c.textSecondary),
                ),
              ],
            ),
          ),
        ),
        ListCard(
          children: [for (final x in expenses) _ExpenseLine(expense: x)],
        ),
        const SizedBox(height: 12),
      ],
    );
  }
}

class _ExpenseLine extends StatelessWidget {
  const _ExpenseLine({required this.expense});
  final Expense expense;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = context.read<BudgetState>();
    final envelope = state.envelopeById(expense.envelopeId);
    return TransactionRow(
      color: envelope?.displayColor ?? CategoryColors.neutral,
      icon: envelope?.displayIcon ?? AppIcons.label,
      title: expense.title ?? envelope?.name ?? l10n.expense,
      details: [
        if (expense.title != null) envelope?.name ?? '',
        if (state.members.length > 1) expense.authorName,
        if (expense.forWhom == ForWhom.shared) l10n.forWhomShared,
        if (expense.forWhomName != null) l10n.forMember(expense.forWhomName!),
        if (expense.estimated) l10n.estimated,
      ].where((s) => s.isNotEmpty).join(' · '),
      meta: formatTime(expense.spentAt.toLocal()),
      amount: formatOut(expense.amountMinor),
      spokenAmount: 'minus ${spokenMinor(expense.amountMinor)}',
      tone: expense.estimated ? AmountTone.estimate : AmountTone.normal,
      onTap: () => openExpense(context, existing: expense),
    );
  }
}

/// Envelope, author and for whom, chosen together and applied at once.
class _FilterSheet extends StatefulWidget {
  const _FilterSheet({required this.initial});
  final HistoryFilters initial;

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late String? _envelopeId = widget.initial.envelopeId;
  late String? _authorId = widget.initial.authorId;
  late String? _forWhom = widget.initial.forWhom;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = context.read<BudgetState>();
    final members = state.members;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        FieldLabel(l10n.envelope),
        ChipWrap(
          children: [
            PillChip(
              label: l10n.allEnvelopes,
              selected: _envelopeId == null,
              onTap: () => setState(() => _envelopeId = null),
            ),
            for (final e in state.envelopes)
              PillChip(
                label: e.name,
                selected: _envelopeId == e.id,
                onTap: () => setState(() => _envelopeId = e.id),
              ),
          ],
        ),
        if (members.length > 1) ...[
          const SizedBox(height: 16),
          FieldLabel(l10n.author),
          ChipWrap(
            children: [
              PillChip(
                label: l10n.anyAuthor,
                selected: _authorId == null,
                onTap: () => setState(() => _authorId = null),
              ),
              for (final m in members)
                PillChip(
                  label: m.displayName,
                  selected: _authorId == m.userId,
                  onTap: () => setState(() => _authorId = m.userId),
                ),
            ],
          ),
          const SizedBox(height: 16),
          FieldLabel(l10n.forWhom),
          ChipWrap(
            children: [
              PillChip(
                label: l10n.forAnybody,
                selected: _forWhom == null,
                onTap: () => setState(() => _forWhom = null),
              ),
              PillChip(
                label: l10n.forWhomShared,
                selected: _forWhom == 'shared',
                onTap: () => setState(() => _forWhom = 'shared'),
              ),
              for (final m in members)
                PillChip(
                  label: m.displayName,
                  selected: _forWhom == m.userId,
                  onTap: () => setState(() => _forWhom = m.userId),
                ),
            ],
          ),
        ],
        const SizedBox(height: 24),
        AppButton(
          label: l10n.showResults,
          raised: true,
          onPressed: () => Navigator.of(context).pop(
            HistoryFilters(
              envelopeId: _envelopeId,
              authorId: _authorId,
              forWhom: _forWhom,
            ),
          ),
        ),
      ],
    );
  }
}
