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
import '../../widgets/app_scaffold.dart';
import '../../widgets/category_tile.dart';
import '../../widgets/labeled_field.dart';
import '../../widgets/screen_header.dart';

/// The plans of all envelopes of a period at once (F17, F19), with what is
/// left to plan worked out as the amounts are typed.
class PlanEditorScreen extends StatefulWidget {
  const PlanEditorScreen({super.key, required this.summary});
  final PeriodSummary summary;

  static Key fieldKey(String envelopeId) => Key('plan-$envelopeId');

  @override
  State<PlanEditorScreen> createState() => _PlanEditorScreenState();
}

class _PlanEditorScreenState extends State<PlanEditorScreen> {
  late final List<EnvelopeFigures> _envelopes;
  late final Map<String, TextEditingController> _fields;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _envelopes = [
      for (final e in context.read<BudgetState>().inOrder(widget.summary))
        if (!e.archived) e,
    ];
    _fields = {
      for (final e in _envelopes)
        e.envelopeId: TextEditingController(
          text: e.planMinor == 0 ? '' : amountText(e.planMinor / 100),
        ),
    };
  }

  @override
  void dispose() {
    for (final f in _fields.values) {
      f.dispose();
    }
    super.dispose();
  }

  /// The typed plan; an empty field is no plan.
  int _typed(EnvelopeFigures e) => parseMinor(_fields[e.envelopeId]!.text) ?? 0;

  String? _problem(AppLocalizations l10n, EnvelopeFigures e) {
    final text = _fields[e.envelopeId]!.text;
    if (text.trim().isNotEmpty && parseMinor(text) == null) {
      return l10n.amountInvalid;
    }
    return _typed(e) != e.planMinor && _typed(e) < e.spentMinor
        ? l10n.errPlanBelowSpent
        : null;
  }

  /// Wolne pieniądze once the typed plans are in: the balance less what is
  /// still to spend of every plan.
  int get _free {
    var free = widget.summary.freeMinor;
    for (final e in _envelopes) {
      int rest(int plan) => plan > e.spentMinor ? plan - e.spentMinor : 0;
      free -= rest(_typed(e)) - rest(e.planMinor);
    }
    return free;
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    if (_envelopes.any((e) => _problem(l10n, e) != null)) {
      Haptics.error();
      return;
    }
    final state = context.read<BudgetState>();
    final navigator = Navigator.of(context);
    final changed = [
      for (final e in _envelopes)
        if (_typed(e) != e.planMinor) e,
    ];
    // the ones that go down first: they free money for the others
    changed.sort(
      (a, b) => (_typed(a) - a.planMinor).compareTo(_typed(b) - b.planMinor),
    );
    setState(() => _saving = true);
    var ok = true;
    for (final e in changed) {
      ok = await attemptMoney(
        context,
        () => state.repository.setPlan(
          widget.summary.period.id,
          e.envelopeId,
          _typed(e),
        ),
      );
      if (!ok || !mounted) break;
    }
    await state.refresh();
    if (!mounted) return;
    if (ok) {
      Haptics.success();
      navigator.pop();
    } else {
      setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = AppColors.of(context);
    final period = widget.summary.period;
    final free = _free;
    final changed = _envelopes.any((e) => _typed(e) != e.planMinor);
    return PopScope(
      canPop: !changed || _saving,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final navigator = Navigator.of(context);
        if (await confirmDiscard(context, l10n)) navigator.pop();
      },
      child: AppScaffold(
        topBar: FormTopBar(modal: true, title: l10n.editPlan),
        actions: [
          MergeSemantics(
            child: Row(
              children: [
                if (free < 0) ...[
                  Icon(AppIcons.warning, size: 20, fill: 1, color: c.warning),
                  const SizedBox(width: 8),
                ],
                Expanded(
                  child: Text(
                    free < 0 ? l10n.plansExceedBalance : l10n.freeMoneyLabel,
                    style: AppType.body2.copyWith(
                      color: free < 0 ? c.warning : c.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  formatExact(free),
                  key: const Key('plan-free'),
                  semanticsLabel: spokenExact(free),
                  style: AppType.amount1.copyWith(
                    color: free < 0 ? c.warning : c.text,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          AppButton(label: l10n.savePlan, busy: _saving, onPressed: _save),
        ],
        body: ListView(
          padding: pagePadding(context, actions: true),
          children: [
            Text(
              '${formatRange(period.startsOn, period.endsOn)}\n'
              '${l10n.planBalanceOf(formatExact(widget.summary.balanceMinor))}',
              style: AppType.body2.copyWith(color: c.textSecondary),
            ),
            const SizedBox(height: 16),
            for (final (i, e) in _envelopes.indexed) ...[
              if (i > 0) const SizedBox(height: 20),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: CategoryTile(
                      color: e.envelope.displayColor,
                      icon: e.envelope.displayIcon,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: LabeledField(
                      fieldKey: PlanEditorScreen.fieldKey(e.envelopeId),
                      label: e.name,
                      controller: _fields[e.envelopeId]!,
                      enabled: period.isOpen && !_saving,
                      hint: '0',
                      suffixText: 'zł',
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      textInputAction: i == _envelopes.length - 1
                          ? TextInputAction.done
                          : TextInputAction.next,
                      errorText: _problem(l10n, e),
                      helper: [
                        l10n.spentAmount(formatExactShort(e.spentMinor)),
                        if (e.recurringMinor > 0)
                          l10n.recurringInPlan(
                            formatExactShort(e.recurringMinor),
                          ),
                      ].join(' · '),
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
