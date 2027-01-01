import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../state/auth_state.dart';
import '../../state/budget_state.dart';
import '../../theme/app_theme.dart';
import '../../theme/envelope_visuals.dart';
import '../../util/amount_entry.dart';
import '../../util/dates.dart';
import '../../util/haptics.dart';
import '../../util/money_format.dart';
import '../../util/money_steps.dart';
import '../../widgets/amount_keypad.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/app_sheet.dart';
import '../../widgets/category_tile.dart';
import '../../widgets/date_field.dart';
import '../../widgets/labeled_field.dart';
import '../../widgets/messages.dart';
import '../../widgets/pill_chip.dart';
import '../../widgets/screen_header.dart';

Future<void> openExpense(
  BuildContext context, {
  String? envelopeId,
  Expense? existing,
}) => Navigator.of(context).push(
  MaterialPageRoute<void>(
    fullscreenDialog: true,
    builder: (_) =>
        AddExpenseScreen(initialEnvelopeId: envelopeId, existing: existing),
  ),
);

/// Amount-first entry of an expense in the current period of the household
/// on screen (F08), or editing one when [existing] is given (F09). When it
/// does not fit the plan or the balance, the steps of F08 ask what to do.
class AddExpenseScreen extends StatefulWidget {
  const AddExpenseScreen({super.key, this.initialEnvelopeId, this.existing});

  final String? initialEnvelopeId;
  final Expense? existing;

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  late final _amount = AmountEntry(widget.existing?.amountMinor);
  final _titleController = TextEditingController();

  String? _envelopeId;
  DateTime _spentAt = DateTime.now();
  bool _dated = false;
  ForWhom? _forWhom;
  String? _forWhomUserId;
  bool _saving = false;
  bool _touched = false;
  String? _envelopeError;

  bool get _isEdit => widget.existing != null;

  bool _closedIn(BudgetState state) {
    final e = widget.existing;
    if (e == null) return false;
    return state.periods.any(
      (p) => p.id == e.periodId && p.status == PeriodStatus.closed,
    );
  }

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    if (e != null) {
      _envelopeId = e.envelopeId;
      _spentAt = e.spentAt.toLocal();
      _dated = true;
      _titleController.text = e.title ?? '';
      _forWhom = e.forWhom;
      _forWhomUserId = e.forWhomUserId;
    } else {
      _envelopeId = widget.initialEnvelopeId;
    }
    _amount.addListener(_edited);
    _titleController.addListener(_edited);
  }

  @override
  void dispose() {
    _amount.dispose();
    _titleController.dispose();
    super.dispose();
  }

  void _edited() {
    if (!mounted) return;
    setState(() => _touched = _touched || _changed);
  }

  bool get _changed {
    final e = widget.existing;
    return e == null
        ? !_amount.isEmpty || _titleController.text.trim().isNotEmpty
        : _amount.minor != e.amountMinor ||
              _titleController.text != (e.title ?? '');
  }

  void _set(VoidCallback change) => setState(() {
    change();
    if (_isEdit) _touched = true;
  });

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final state = context.read<BudgetState>();
    final household = state.household;
    if (_amount.minor <= 0 || _saving || household == null) return;
    if (_envelopeId == null) {
      Haptics.error();
      setState(() => _envelopeError = l10n.chooseEnvelope);
      return;
    }
    setState(() => _saving = true);
    final title = _titleController.text.trim();
    final draft = ExpenseDraft(
      envelopeId: _envelopeId!,
      amountMinor: _amount.minor,
      spentAt: _dated ? _spentAt : DateTime.now(),
      title: title.isEmpty ? null : title,
      forWhom: _forWhom,
      forWhomUserId: _forWhom == ForWhom.member ? _forWhomUserId : null,
    );
    final outcome = await sendWithSteps(
      context,
      draft.amountMinor,
      (decision) => _isEdit
          ? state.repository.updateExpense(
              widget.existing!.id,
              draft,
              decision: decision,
            )
          : state.repository.addExpense(
              household.id,
              draft,
              decision: decision,
            ),
    );
    if (!mounted) return;
    if (outcome == null) {
      setState(() => _saving = false); // stay here so nothing typed is lost
      return;
    }
    await state.refresh();
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final plain =
        outcome.transferredMinor <= 0 &&
        outcome.raisedPlanMinor <= 0 &&
        !outcome.plansExceedBalance;
    plain ? Haptics.success() : Haptics.warning();
    if (outcome.transferredMinor > 0) {
      final transferred = formatExact(outcome.transferredMinor);
      showMessage(
        messenger,
        outcome.raisedPlanMinor > 0
            ? l10n.broughtAndRaised(
                transferred,
                formatExact(outcome.raisedPlanMinor),
              )
            : l10n.brought(transferred),
        warning: true,
      );
    } else if (outcome.raisedPlanMinor > 0) {
      showMessage(
        messenger,
        l10n.planRaised(formatExact(outcome.raisedPlanMinor)),
        warning: true,
      );
    } else if (outcome.plansExceedBalance) {
      showMessage(messenger, l10n.plansExceedBalance, warning: true);
    } else if (_isEdit) {
      showMessage(messenger, l10n.changesSaved);
    } else {
      showMessage(
        messenger,
        l10n.expenseAdded(formatMinor(outcome.expense.amountMinor)),
        action: l10n.undo,
        onAction: () => _quietly(
          () => state.change((repo) => repo.deleteExpense(outcome.expense.id)),
          () => showMessage(messenger, l10n.expenseDeleted),
          (message) => showMessage(messenger, message),
          l10n,
        ),
      );
    }
    Navigator.of(context).pop(true);
  }

  static Future<void> _quietly(
    Future<void> Function() action,
    VoidCallback done,
    void Function(String message) failed,
    AppLocalizations l10n,
  ) async {
    Haptics.light();
    final problem = await moneyProblem(l10n, action);
    problem == null ? done() : failed(problem);
  }

  int? _shareAfter(BudgetState state, String? email) {
    final summary = state.currentSummary;
    final me = state.memberWith(email);
    if (summary == null || me == null) return null;
    final share =
        summary.shares
            .where((s) => s.userId == me.userId)
            .firstOrNull
            ?.shareMinor ??
        0;
    return share - max(0, _amount.minor - summary.nobodyLeftMinor);
  }

  Future<void> _chooseHousehold(BudgetState state) async {
    final l10n = AppLocalizations.of(context);
    final id = await chooseFromSheet<String>(
      context,
      title: l10n.chooseHousehold,
      selected: state.household?.id,
      options: [for (final h in state.households) SheetOption(h.id, h.name)],
    );
    if (id == null || id == state.household?.id || !mounted) return;
    setState(() {
      _envelopeId = null;
      _forWhom = null;
      _forWhomUserId = null;
    });
    await attemptMoney(context, () => state.selectHousehold(id));
  }

  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context);
    final state = context.read<BudgetState>();
    final messenger = ScaffoldMessenger.of(context);
    final householdId = state.household!.id;
    setState(() => _saving = true);
    final deleted = await attemptMoney(
      context,
      () => state.change((repo) => repo.deleteExpense(widget.existing!.id)),
    );
    if (!mounted) return;
    if (!deleted) {
      setState(() => _saving = false);
      return;
    }
    Haptics.medium();
    showMessage(
      messenger,
      l10n.expenseDeleted,
      action: l10n.undo,
      onAction: () => _quietly(
        () => state.restoreDeletedExpense(householdId),
        () => showMessage(messenger, l10n.expenseRestored),
        (message) => showMessage(messenger, message),
        l10n,
      ),
    );
    Navigator.of(context).pop(true);
  }

  void _setMoment(DateTime at) {
    final now = DateTime.now();
    _set(() {
      // an expense is never dated in the future
      _spentAt = at.isAfter(now) ? now : at;
      _dated = true;
    });
  }

  Future<void> _pickDate(Period period) async {
    final now = DateTime.now();
    final picked = await pickDay(
      context,
      title: AppLocalizations.of(context).date,
      initial: _spentAt,
      first: period.startsOn,
      last: period.endsOn.isBefore(now) ? period.endsOn : now,
    );
    if (picked == null || !mounted) return;
    _setMoment(
      DateTime(
        picked.year,
        picked.month,
        picked.day,
        _spentAt.hour,
        _spentAt.minute,
      ),
    );
  }

  Future<void> _pickTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_spentAt),
    );
    if (time == null || !mounted) return;
    _setMoment(
      DateTime(
        _spentAt.year,
        _spentAt.month,
        _spentAt.day,
        time.hour,
        time.minute,
      ),
    );
  }

  Future<void> _pickForWhom(List<Member> members) async {
    final l10n = AppLocalizations.of(context);
    final current = switch (_forWhom) {
      null => '',
      ForWhom.shared => 'shared',
      ForWhom.member => _forWhomUserId ?? '',
    };
    final chosen = await chooseFromSheet<String>(
      context,
      title: l10n.forWhom,
      selected: current,
      options: [
        SheetOption('', l10n.forWhomNobody),
        SheetOption('shared', l10n.forWhomShared, subtitle: l10n.forWhomHint),
        for (final m in members) SheetOption(m.userId, m.displayName),
      ],
    );
    if (chosen == null) return;
    _set(() {
      _forWhom = chosen.isEmpty
          ? null
          : chosen == 'shared'
          ? ForWhom.shared
          : ForWhom.member;
      _forWhomUserId = _forWhom == ForWhom.member ? chosen : null;
    });
  }

  Future<void> _describe() async {
    final l10n = AppLocalizations.of(context);
    final text = await askText(
      context,
      title: l10n.description,
      label: l10n.descriptionOptional,
      hint: l10n.descriptionHint,
      initial: _titleController.text,
      action: l10n.save,
    );
    if (text != null) _titleController.text = text;
  }

  void _chooseEnvelope(String id) => _set(() {
    _envelopeId = id;
    _envelopeError = null;
  });

  Future<void> _moreEnvelopes(List<Envelope> envelopes) async {
    final id = await chooseFromSheet<String>(
      context,
      title: AppLocalizations.of(context).chooseEnvelope,
      selected: _envelopeId ?? '',
      options: [
        for (final e in envelopes)
          SheetOption(
            e.id,
            e.name,
            leading: CategoryTile(color: e.displayColor, icon: e.displayIcon),
          ),
      ],
    );
    if (id != null) _chooseEnvelope(id);
  }

  Future<void> _leave() async {
    final l10n = AppLocalizations.of(context);
    final navigator = Navigator.of(context);
    final leave = await confirmDiscard(context, l10n);
    if (leave) navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = AppColors.of(context);
    final state = context.watch<BudgetState>();
    final household = state.household;
    final closed = _closedIn(state);
    final figures = closed
        ? null
        : state.currentSummary?.envelopes
              .where((e) => e.envelopeId == _envelopeId)
              .firstOrNull;
    final period = household?.current;
    final others = state.members;
    final shareAfter = _isEdit || others.length < 2
        ? null
        : _shareAfter(state, context.watch<AuthState>().email);
    final title = _titleController.text.trim();
    final left = (figures?.leftMinor ?? 0) - (_isEdit ? 0 : _amount.minor);

    return PopScope(
      canPop: !_touched || _saving,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leave();
      },
      child: AppScaffold(
        topBar: FormTopBar(
          modal: true,
          title: _isEdit ? l10n.editExpense : l10n.newExpense,
          actions: [
            if (_isEdit && !closed)
              AppButton(
                label: l10n.delete,
                kind: ButtonKind.dangerText,
                size: ButtonSize.s,
                onPressed: _saving ? null : _delete,
              ),
          ],
        ),
        actions: [
          if (!closed) AmountKeypad(entry: _amount, onSubmit: _save),
          const SizedBox(height: 4),
          AppButton(
            label: l10n.save,
            busy: _saving,
            onPressed:
                household == null || household.frozen || _amount.minor <= 0
                ? null
                : _save,
          ),
        ],
        body: LayoutBuilder(
          builder: (context, box) => SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 24),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: max(0, box.maxHeight - 24),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  if (household?.frozen == true || closed)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                      child: NoticeBanner(
                        tone: closed ? NoticeTone.info : NoticeTone.warning,
                        title: closed
                            ? l10n.closedOnlyTitle
                            : l10n.errMemberFrozen,
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: AmountDisplay(
                      entry: _amount,
                      hero: lowScreen(context),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: TouchChip(
                      label: title.isEmpty ? l10n.addDescription : title,
                      empty: title.isEmpty,
                      onTap: _describe,
                    ),
                  ),
                  if (shareAfter != null && shareAfter < 0 && _amount.minor > 0)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
                      child: Text(
                        l10n.shareWarning(formatExact(shareAfter)),
                        textAlign: TextAlign.center,
                        style: AppType.caption.copyWith(color: c.warning),
                      ),
                    ),
                  const SizedBox(height: 8),
                  _EnvelopePicker(
                    envelopes: state.activeEnvelopes,
                    selectedId: _envelopeId,
                    onSelect: closed ? null : _chooseEnvelope,
                    onMore: closed
                        ? null
                        : () => _moreEnvelopes(state.activeEnvelopes),
                  ),
                  if (_envelopeError != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: FieldError(_envelopeError!),
                    )
                  else if (figures != null)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
                      child: Text(
                        left < 0
                            ? l10n.overBy(formatShort(-left))
                            : l10n.leftAmount(formatShort(left)),
                        style: AppType.caption.copyWith(
                          color: left < 0 ? c.warning : c.textSecondary,
                        ),
                      ),
                    ),
                  const SizedBox(height: 8),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      children: [
                        if (period != null) ...[
                          ActionChipPill(
                            icon: AppIcons.calendarToday,
                            label: dayChip(
                              _spentAt,
                              today: l10n.today,
                              yesterday: l10n.yesterday,
                            ),
                            changed:
                                dayOf(_spentAt) != dayOf(DateTime.now()) &&
                                !_isEdit,
                            onTap: closed ? null : () => _pickDate(period),
                          ),
                          if (_isEdit || _dated) ...[
                            const SizedBox(width: 8),
                            ActionChipPill(
                              icon: AppIcons.schedule,
                              label: formatTime(_spentAt),
                              onTap: closed ? null : _pickTime,
                            ),
                          ],
                        ],
                        if (!_isEdit && state.households.length > 1) ...[
                          const SizedBox(width: 8),
                          ActionChipPill(
                            icon: AppIcons.home,
                            label: household?.name ?? '',
                            onTap: _saving
                                ? null
                                : () => _chooseHousehold(state),
                          ),
                        ],
                        // F28: hidden while the household has one member
                        if (others.length > 1) ...[
                          const SizedBox(width: 8),
                          ActionChipPill(
                            icon: AppIcons.person,
                            label: switch (_forWhom) {
                              null => l10n.forWhom,
                              ForWhom.shared => l10n.forWhomShared,
                              ForWhom.member => l10n.forMember(
                                others
                                        .where(
                                          (m) => m.userId == _forWhomUserId,
                                        )
                                        .firstOrNull
                                        ?.displayName ??
                                    '',
                              ),
                            },
                            empty: _forWhom == null,
                            changed: _forWhom != null,
                            onTap: closed ? null : () => _pickForWhom(others),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class TouchChip extends StatelessWidget {
  const TouchChip({
    super.key,
    required this.label,
    required this.empty,
    required this.onTap,
  });

  final String label;
  final bool empty;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: minTouchTarget,
            minWidth: 160,
          ),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: Container(
              constraints: const BoxConstraints(minHeight: 40, minWidth: 160),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: ShapeDecoration(
                color: c.surface,
                shape: const StadiumBorder(),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (empty) ...[
                    Icon(AppIcons.edit, size: 16, color: c.textSecondary),
                    const SizedBox(width: 8),
                  ],
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppType.body2.copyWith(
                        color: empty ? c.textSecondary : c.text,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EnvelopePicker extends StatefulWidget {
  const _EnvelopePicker({
    required this.envelopes,
    required this.selectedId,
    required this.onSelect,
    required this.onMore,
  });

  final List<Envelope> envelopes;
  final String? selectedId;
  final ValueChanged<String>? onSelect;
  final VoidCallback? onMore;

  @override
  State<_EnvelopePicker> createState() => _EnvelopePickerState();
}

class _EnvelopePickerState extends State<_EnvelopePicker> {
  late final _scroll = ScrollController(
    initialScrollOffset: max(0, _index - 1) * CategoryChoice.widthOf(context),
  );

  int get _index =>
      widget.envelopes.indexWhere((e) => e.id == widget.selectedId);

  @override
  void didUpdateWidget(_EnvelopePicker old) {
    super.didUpdateWidget(old);
    if (widget.selectedId == old.selectedId || _index < 0) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      final width = CategoryChoice.widthOf(context);
      final at = _index * width;
      final view = _scroll.position;
      if (at >= view.pixels &&
          at + width <= view.pixels + view.viewportDimension - 12) {
        return;
      }
      final target = (at - width).clamp(0.0, view.maxScrollExtent);
      AppMotion.reduced(context)
          ? _scroll.jumpTo(target)
          : _scroll.animateTo(
              target,
              duration: AppMotion.d250,
              curve: AppMotion.standard,
            );
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = AppColors.of(context);
    if (widget.envelopes.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Text(
          l10n.noEnvelopesForExpense,
          textAlign: TextAlign.center,
          style: AppType.body2.copyWith(color: c.textSecondary),
        ),
      );
    }
    return SingleChildScrollView(
      controller: _scroll,
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final e in widget.envelopes)
            CategoryChoice(
              label: e.name,
              color: e.displayColor,
              icon: e.displayIcon,
              selected: e.id == widget.selectedId,
              onTap: widget.onSelect == null
                  ? null
                  : () => widget.onSelect!(e.id),
            ),
          if (widget.envelopes.length > 4)
            CategoryChoice(
              label: l10n.moreEnvelopes,
              color: CategoryColors.neutral,
              icon: AppIcons.gridView,
              selected: false,
              onTap: widget.onMore,
            ),
        ],
      ),
    );
  }
}
