import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../state/budget_state.dart';
import '../../theme/app_theme.dart';
import '../../util/amounts.dart';
import '../../util/money_format.dart';
import '../../util/money_steps.dart';
import '../../widgets/app_button.dart';
import '../../widgets/date_field.dart';
import '../../widgets/labeled_field.dart';
import '../../widgets/pill_chip.dart';
import '../../widgets/screen_header.dart';
import '../../widgets/surface_card.dart';
import 'cycle_picker.dart';

/// The default envelopes (F11), offered in the wizard.
const defaultEnvelopes = [
  'Jedzenie',
  'Mieszkanie i rachunki',
  'Transport',
  'Zdrowie',
  'Rozrywka',
  'Ubrania',
  'Inne',
];

enum _Step { household, envelopes, income, transfer, done }

/// The first start (F30): a household ("Dom", monthly from the 1st) with its
/// envelopes, the first income into the wallet and the first transfer into
/// the household. Every step after the first can be left for later.
class SetupWizardScreen extends StatefulWidget {
  const SetupWizardScreen({super.key});

  @override
  State<SetupWizardScreen> createState() => _SetupWizardScreenState();
}

class _SetupWizardScreenState extends State<SetupWizardScreen> {
  late final bool _first = context.read<BudgetState>().households.isEmpty;
  late final List<_Step> _steps = [
    _Step.household,
    _Step.envelopes,
    if (_first) _Step.income,
    _Step.transfer,
    _Step.done,
  ];
  int _index = 0;
  late final _name = TextEditingController(text: _first ? 'Dom' : '');
  final _income = TextEditingController();
  final _transfer = TextEditingController();
  final _customEnvelopeController = TextEditingController();

  Cycle _cycle = const Cycle.monthly();
  DateTime? _manualEnd;
  final Set<String> _envelopes = {'Mieszkanie i rachunki'};
  bool _busy = false;
  String? _error;
  Household? _household;
  int? _walletAfterIncome;

  _Step get _step => _steps[_index];

  @override
  void initState() {
    super.initState();
    _income.addListener(_typed);
    _transfer.addListener(_typed);
    _name.addListener(_typed);
  }

  @override
  void dispose() {
    _name.dispose();
    _income.dispose();
    _transfer.dispose();
    _customEnvelopeController.dispose();
    super.dispose();
  }

  void _typed() => setState(() => _error = null);

  int get _incomeMinor => _first ? (parseMinor(_income.text) ?? 0) : 0;

  int _availableIn(BudgetState state) =>
      _walletAfterIncome ?? state.wallet.balanceMinor + _incomeMinor;

  List<String> get _offeredEnvelopes => [
    ...defaultEnvelopes,
    ..._envelopes.where((e) => !defaultEnvelopes.contains(e)),
  ];

  String? _problem(AppLocalizations l10n) {
    switch (_step) {
      case _Step.household:
        final name = _name.text.trim();
        if (name.isEmpty) return l10n.enterName;
        final taken = context.read<BudgetState>().households.any(
          (h) => h.name.toLowerCase() == name.toLowerCase(),
        );
        return taken ? l10n.householdNameTaken : null;
      case _Step.income:
        return amountProblem(l10n, _income.text);
      case _Step.transfer:
        return amountProblem(l10n, _transfer.text);
      case _Step.envelopes:
      case _Step.done:
        return null;
    }
  }

  void _addCustomEnvelope() {
    final name = _customEnvelopeController.text.trim();
    if (name.isEmpty) return;
    final known = [
      ..._envelopes,
      ...defaultEnvelopes,
    ].where((e) => e.toLowerCase() == name.toLowerCase()).firstOrNull;
    setState(() {
      _envelopes.add(known ?? name);
      _customEnvelopeController.clear();
    });
  }

  Future<void> _next() async {
    if (_step == _Step.done) {
      Navigator.of(context).pop();
      return;
    }
    final problem = _problem(AppLocalizations.of(context));
    if (problem != null) {
      setState(() => _error = problem);
      return;
    }
    if (_step == _Step.envelopes) _addCustomEnvelope();
    if (_step == _Step.income) _transfer.text = _income.text;
    if (_step == _Step.transfer) {
      await _deposit(parseMinor(_transfer.text)!);
      return;
    }
    setState(() => _index++);
  }

  Future<void> _deposit(int amountMinor) async {
    final available = _availableIn(context.read<BudgetState>());
    if (amountMinor > available) {
      final topUp = await confirmTopUp(
        context,
        amountMinor: amountMinor,
        walletMinor: available,
      );
      if (!topUp || !mounted) return;
    }
    await _finish(amountMinor, topUpMinor: max(0, amountMinor - available));
  }

  Future<void> _later() async {
    if (_step == _Step.transfer) {
      await _finish(0);
    } else {
      setState(() => _index++);
    }
  }

  Future<void> _finish(int transferMinor, {int topUpMinor = 0}) async {
    final state = context.read<BudgetState>();
    setState(() => _busy = true);
    final ok = await attemptMoney(context, () async {
      final household = _household ??= await state.createHousehold(
        name: _name.text.trim(),
        cycle: _cycle,
        firstEndsOn: _cycle.kind == CycleKind.manual ? _firstEnd : null,
        envelopes: _offeredEnvelopes.where(_envelopes.contains).toList(),
      );
      final incomeMinor =
          (_walletAfterIncome == null ? _incomeMinor : 0) + topUpMinor;
      if (incomeMinor > 0) {
        final walletMinor = _availableIn(state) + topUpMinor;
        await state.repository.addIncome(
          amountMinor: incomeMinor,
          onDate: DateTime.now(),
        );
        _walletAfterIncome = walletMinor;
      }
      if (transferMinor > 0) {
        await state.repository.transfer(household.current.id, transferMinor);
      }
      await state.refresh();
    });
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (ok) _index++;
    });
  }

  DateTime get _firstEnd =>
      _manualEnd ?? DateTime.now().add(const Duration(days: 30));

  void _back() => setState(() {
    _error = null;
    _index--;
  });

  Future<void> _stop() async {
    final l10n = AppLocalizations.of(context);
    final navigator = Navigator.of(context);
    final stop = await confirmDanger(
      context,
      title: l10n.wizardStopTitle,
      body: l10n.wizardStopBody,
      action: l10n.wizardStop,
    );
    if (stop) navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = AppColors.of(context);
    final theme = Theme.of(context);
    final skippable =
        (_step == _Step.income && _income.text.trim().isEmpty) ||
        (_step == _Step.transfer && _transfer.text.trim().isEmpty);
    final hasBack = _index > 0 && _step != _Step.done && _household == null;
    return PopScope(
      canPop: _index == 0 || _step == _Step.done || _household != null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !_busy) _stop();
      },
      child: Scaffold(
        appBar: FormTopBar(
          title: _first ? l10n.wizardTitle : l10n.newHousehold,
          where: l10n.wizardStep(_index + 1, _steps.length),
        ),
        bottomNavigationBar: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          child: Row(
            children: [
              if (hasBack) ...[
                Expanded(
                  child: AppButton(
                    label: l10n.back,
                    kind: ButtonKind.secondary,
                    onPressed: _busy ? null : _back,
                  ),
                ),
                const SizedBox(width: 10),
              ],
              if (skippable) ...[
                Expanded(
                  child: AppButton(
                    label: l10n.later,
                    kind: ButtonKind.secondary,
                    busy: _busy,
                    onPressed: _later,
                  ),
                ),
              ],
              if (!skippable) ...[
                Expanded(
                  child: AppButton(
                    label: _step == _Step.done ? l10n.wizardFinish : l10n.next,
                    busy: _busy,
                    onPressed: _next,
                  ),
                ),
              ],
            ],
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: switch (_step) {
            _Step.household => [
              Text(
                l10n.wizardHouseholdTitle,
                style: theme.textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(
                l10n.wizardHouseholdBody,
                style: TextStyle(color: c.textMuted),
              ),
              const SizedBox(height: 20),
              LabeledField(
                label: l10n.name,
                controller: _name,
                errorText: _error,
              ),
              const SizedBox(height: 20),
              FieldLabel(l10n.cycle),
              const SizedBox(height: 4),
              Text(
                l10n.cycleHint,
                style: TextStyle(color: c.textMuted, fontSize: 13),
              ),
              const SizedBox(height: 10),
              CycleEditor(
                cycle: _cycle,
                onChanged: (c) => setState(() => _cycle = c),
              ),
              if (_cycle.kind == CycleKind.manual) ...[
                const SizedBox(height: 16),
                DateField(
                  label: l10n.firstPeriodEnd,
                  value: _firstEnd,
                  firstDate: DateTime.now(),
                  lastDate: DateTime(DateTime.now().year + 2),
                  onChanged: (day) => setState(() => _manualEnd = day),
                ),
              ],
            ],
            _Step.envelopes => [
              Text(
                l10n.wizardEnvelopesTitle,
                style: theme.textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(
                l10n.wizardEnvelopesBody,
                style: TextStyle(color: c.textMuted),
              ),
              const SizedBox(height: 12),
              Text(
                l10n.wizardEnvelopesChosen(_envelopes.length),
                style: TextStyle(color: c.textMuted, fontSize: 13),
              ),
              const SizedBox(height: 12),
              ChipWrap(
                children: [
                  for (final e in _offeredEnvelopes)
                    PillChip(
                      label: e,
                      check: true,
                      selected: _envelopes.contains(e),
                      onTap: () => setState(() {
                        if (!_envelopes.contains(e)) {
                          _envelopes.add(e);
                        } else if (_envelopes.length > 1) {
                          _envelopes.remove(e);
                        }
                      }),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _customEnvelopeController,
                      decoration: InputDecoration(
                        labelText: l10n.customEnvelope,
                        hintText: l10n.customEnvelopeHint,
                      ),
                      onSubmitted: (_) => _addCustomEnvelope(),
                    ),
                  ),
                  const SizedBox(width: 10),
                  FilledButton.tonal(
                    onPressed: _addCustomEnvelope,
                    child: Text(l10n.add),
                  ),
                ],
              ),
            ],
            _Step.income => [
              Text(
                l10n.wizardIncomeTitle,
                style: theme.textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(l10n.wizardIncomeBody, style: TextStyle(color: c.textMuted)),
              const SizedBox(height: 20),
              BigAmountField(
                label: l10n.amount,
                controller: _income,
                autofocus: true,
                error: _error,
              ),
            ],
            _Step.transfer => [
              Text(
                l10n.wizardTransferTitle,
                style: theme.textTheme.headlineSmall,
              ),
              const SizedBox(height: 12),
              SurfaceCard(
                child: Row(
                  children: [
                    Icon(Icons.home_outlined, color: c.accent),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _name.text.trim(),
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              LabeledField(
                label: l10n.wizardTransferHowMuch,
                controller: _transfer,
                autofocus: true,
                hint: '0,00',
                suffixText: 'zł',
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                errorText: _error,
              ),
              const SizedBox(height: 8),
              Text(
                l10n.transferHint(
                  formatMinor(_availableIn(context.watch<BudgetState>())),
                ),
                style: TextStyle(color: c.textMuted),
              ),
            ],
            _Step.done => [
              Icon(Icons.check_circle_outline, size: 56, color: c.accent),
              const SizedBox(height: 16),
              Text(l10n.wizardDoneTitle, style: theme.textTheme.headlineSmall),
              const SizedBox(height: 8),
              Text(l10n.wizardDoneBody, style: TextStyle(color: c.textMuted)),
            ],
          },
        ),
      ),
    );
  }
}
