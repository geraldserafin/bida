import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/api_exception.dart';
import '../l10n/app_localizations.dart';
import '../models/models.dart';
import '../state/auth_state.dart';
import '../state/budget_state.dart';
import '../theme/app_theme.dart';
import '../widgets/amount_keypad.dart';
import '../widgets/app_button.dart';
import '../widgets/app_dialog.dart';
import '../widgets/app_sheet.dart';
import '../widgets/category_tile.dart';
import '../widgets/labeled_field.dart';
import '../widgets/messages.dart';
import 'amount_entry.dart';
import 'api_errors.dart';
import 'haptics.dart';
import 'money_format.dart';

/// Sends an expense and walks the user through the steps of F08 when the
/// server says it does not fit:
///
/// 1. the plan grows by itself out of free money (the server does it);
/// 2. "Trzeba podnieść plan": bring the missing money from the wallet and
///    raise the plan (or only raise it, when the balance holds the expense);
/// 3. the wallet would go below zero: confirm it.
///
/// Returns null when the user gave up or the request failed (and was shown).
Future<T?> sendWithSteps<T>(
  BuildContext context,
  int amountMinor,
  Future<T> Function(Decision? decision) send,
) async {
  final l10n = AppLocalizations.of(context);
  final report = _reporter(context);
  Decision? decision;
  for (var step = 0; step < 4; step++) {
    try {
      return await send(decision);
    } on ApiException catch (error) {
      if (!context.mounted) return null;
      switch (error.tag) {
        case 'PlanTooSmall':
          final transfer = error.transferMinor ?? 0;
          final short = error.planShortMinor ?? 0;
          final balance = error.balanceMinor ?? 0;
          final free = error.freeMinor ?? 0;
          // the balance holds the expense: the plans may then exceed it
          final raiseOnly = balance >= amountMinor;
          final choice = await _choose(
            context,
            title: l10n.stepPlanTooSmallTitle,
            body: free > 0
                ? l10n.stepPlanPartlyBody(formatExact(short), formatExact(free))
                : l10n.stepPlanTooSmallBody(formatExact(short)),
            options: [
              if (transfer > 0)
                (l10n.stepBringAndRaise(formatExact(transfer)), 'bring'),
              if (raiseOnly) (l10n.stepRaiseOnly, 'raise'),
            ],
          );
          if (choice == null) return null;
          decision = Decision(
            raisePlan: true,
            transferMinor: choice == 'bring' ? transfer : 0,
          );
        case 'NotEnoughInPeriod':
          final transfer = error.transferMinor ?? 0;
          final choice = await _choose(
            context,
            title: l10n.stepNotEnoughTitle,
            body: l10n.stepNotEnoughBody(formatExact(error.balanceMinor ?? 0)),
            options: [(l10n.stepBring(formatExact(transfer)), 'bring')],
          );
          if (choice == null) return null;
          decision = Decision(raisePlan: true, transferMinor: transfer);
        case 'WalletWouldGoNegative':
          final ok = await confirmDanger(
            context,
            title: l10n.stepWalletNegativeTitle,
            body: l10n.stepWalletNegativeBody(
              formatExact((error.walletMinor ?? 0) - (error.neededMinor ?? 0)),
            ),
            action: l10n.stepWalletNegativeConfirm,
          );
          if (!ok || decision == null) return null;
          decision = decision.copyWith(allowNegativeWallet: true);
        default:
          report(moneyErrorMessage(l10n, error));
          return null;
      }
    }
  }
  return null;
}

/// Sends a correction of an income (F25). When it would put the wallet below
/// zero the user chooses: take the missing amount back from a household, or
/// keep the minus until the next income. Returns whether it went through.
Future<bool> sendWithCorrection(
  BuildContext context,
  List<Household> households,
  Future<void> Function(Correction? correction) send,
) async {
  final l10n = AppLocalizations.of(context);
  final report = _reporter(context);
  try {
    await send(null);
    return true;
  } on ApiException catch (error) {
    if (!context.mounted) return false;
    if (error.tag != 'WalletWouldGoNegative') {
      report(moneyErrorMessage(l10n, error));
      return false;
    }
    final choice = await _choose(
      context,
      title: l10n.correctionTitle,
      body: l10n.correctionBody(formatExact(error.neededMinor ?? 0)),
      options: [
        for (final h in households)
          (l10n.correctionWithdrawFrom(h.name), h.current.id),
        (l10n.correctionKeepMinus, ''),
      ],
    );
    if (choice == null || !context.mounted) return false;
    return attemptMoney(
      context,
      () => send(
        choice.isEmpty
            ? const Correction.keepMinus()
            : Correction.withdrawFrom(choice),
      ),
    );
  }
}

Future<MoveOutcome?> transferWithTopUp(
  BuildContext context,
  BudgetState state,
  String periodId,
  int amountMinor,
) async {
  final l10n = AppLocalizations.of(context);
  final report = _reporter(context);
  final int walletMinor;
  try {
    return await state.change((repo) => repo.transfer(periodId, amountMinor));
  } on ApiException catch (error) {
    final balance = switch (error.tag) {
      'NotEnoughMoney' => error.availableMinor,
      'WalletNegative' => error.walletMinor,
      _ => null,
    };
    if (balance == null) {
      report(moneyErrorMessage(l10n, error));
      return null;
    }
    walletMinor = balance;
  }
  if (!context.mounted) return null;
  final topUp = await confirmTopUp(
    context,
    amountMinor: amountMinor,
    walletMinor: walletMinor,
  );
  if (!topUp || !context.mounted) return null;
  MoveOutcome? outcome;
  await attemptMoney(context, () async {
    await state.change(
      (repo) => repo.addIncome(
        amountMinor: amountMinor - walletMinor,
        onDate: DateTime.now(),
      ),
    );
    outcome = await state.change(
      (repo) => repo.transfer(periodId, amountMinor),
    );
  });
  return outcome;
}

Future<bool> confirmTopUp(
  BuildContext context, {
  required int amountMinor,
  required int walletMinor,
}) async {
  final l10n = AppLocalizations.of(context);
  final missing = formatExact(amountMinor - walletMinor);
  return await showAppSheet<bool>(
        context,
        title: l10n.topUpTitle(missing),
        builder: (ctx) {
          final c = AppColors.of(ctx);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CategoryTile(
                    color: c.warning,
                    icon: AppIcons.accountBalanceWallet,
                    size: 48,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      l10n.topUpBody,
                      style: AppType.body2.copyWith(color: c.textSecondary),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ValueRow(
                label: l10n.topUpDeposit,
                value: formatExact(amountMinor),
              ),
              ValueRow(
                label: l10n.walletBalance,
                value: formatExact(walletMinor),
              ),
              const SizedBox(height: 24),
              AppButton(
                label: l10n.topUpAction(missing),
                raised: true,
                onPressed: () => Navigator.of(ctx).pop(true),
              ),
              const SizedBox(height: 8),
              AppButton(
                label: l10n.cancel,
                kind: ButtonKind.tonal,
                raised: true,
                onPressed: () => Navigator.of(ctx).pop(false),
              ),
            ],
          );
        },
      ) ==
      true;
}

/// Like `attempt`, with the messages of the money rules.
Future<bool> attemptMoney(
  BuildContext context,
  Future<void> Function() action,
) async {
  final report = _reporter(context);
  final l10n = AppLocalizations.of(context);
  try {
    await action();
    return true;
  } on ApiException catch (error) {
    report(moneyErrorMessage(l10n, error));
    return false;
  }
}

Future<String?> moneyProblem(
  AppLocalizations l10n,
  Future<void> Function() action,
) async {
  try {
    await action();
    return null;
  } on ApiException catch (error) {
    return moneyErrorMessage(l10n, error);
  }
}

Future<bool> confirmDiscard(
  BuildContext context,
  AppLocalizations l10n,
) async =>
    await showAppDialog<bool>(
      context,
      title: l10n.discardTitle,
      body: l10n.discardBody,
      cancelLabel: l10n.keepEditing,
      choices: [DialogChoice(true, l10n.discard, kind: ButtonKind.danger)],
    ) ==
    true;

void Function(String message) _reporter(BuildContext context) {
  if (ModalRoute.of(context) is! PopupRoute) {
    final messenger = ScaffoldMessenger.of(context);
    return (message) {
      Haptics.error();
      showMessage(messenger, message);
    };
  }
  return (message) {
    if (!context.mounted) return;
    Haptics.error();
    showAppDialog<void>(
      context,
      title: AppLocalizations.of(context).actionFailed,
      body: message,
      choices: const [],
      cancelLabel: AppLocalizations.of(context).back,
    );
  };
}

/// What a refusal of the money rules means, in words; the generic message
/// for the others.
String moneyErrorMessage(AppLocalizations l10n, ApiException error) =>
    switch (error.tag) {
      'NotEnoughMoney' => l10n.errNotEnoughMoney(
        formatExact(error.availableMinor ?? 0),
      ),
      'WalletNegative' => l10n.errWalletNegative,
      'PlanBelowSpent' => l10n.errPlanBelowSpent,
      'PeriodClosed' => l10n.errPeriodClosed,
      'PeriodNotCurrent' => l10n.errPeriodNotCurrent,
      'DateOutsidePeriod' => l10n.errDateOutsidePeriod,
      'MemberFrozen' => l10n.errMemberFrozen,
      'LastOwner' => l10n.errLastOwner,
      'LastEnvelope' => l10n.errLastEnvelope,
      'EnvelopeHasExpenses' => l10n.errEnvelopeHasExpenses,
      'DuplicateEnvelopeName' => l10n.errDuplicateEnvelope,
      'AlreadyMember' => l10n.errAlreadyMember,
      'NextPeriodOpen' => l10n.errNextPeriodOpen,
      'InvalidPeriodEnd' => l10n.errInvalidPeriodEnd,
      'CannotUndo' => l10n.errCannotUndo,
      'ConfirmationMismatch' => l10n.errConfirmationMismatch,
      'Forbidden' => l10n.errForbidden,
      'NegativeShare' => l10n.errNegativeShare(
        error.negativeShares
            .map(
              (e) => '${e.name} (${e.household}): ${formatExact(e.shareMinor)}',
            )
            .join(', '),
      ),
      _ => apiErrorMessage(l10n, error),
    };

Future<String?> _choose(
  BuildContext context, {
  required String title,
  required String body,
  required List<(String, String)> options,
}) => showAppDialog<String>(
  context,
  title: title,
  body: body,
  choices: [
    for (final (i, (label, value)) in options.indexed)
      DialogChoice(
        value,
        label,
        kind: i == 0 ? ButtonKind.primary : ButtonKind.tonal,
      ),
  ],
);

/// Asks before something that cannot be taken back.
Future<bool> confirmDanger(
  BuildContext context, {
  required String title,
  required String body,
  required String action,
  bool danger = true,
}) async =>
    await showAppDialog<bool>(
      context,
      title: title,
      body: body,
      danger: danger,
      choices: [
        DialogChoice(
          true,
          action,
          kind: danger ? ButtonKind.danger : ButtonKind.primary,
        ),
      ],
    ) ==
    true;

/// Asks for an amount in złoty; returns it in grosze.
Future<int?> askAmount(
  BuildContext context, {
  required String title,
  String? message,
  int? initialMinor,
  String? action,
}) => showAppSheet<int>(
  context,
  title: title,
  builder: (_) =>
      _AmountForm(message: message, initialMinor: initialMinor, action: action),
);

class _AmountForm extends StatefulWidget {
  const _AmountForm({
    required this.message,
    required this.initialMinor,
    required this.action,
  });

  final String? message;
  final int? initialMinor;
  final String? action;

  @override
  State<_AmountForm> createState() => _AmountFormState();
}

class _AmountFormState extends State<_AmountForm> {
  late final _entry = AmountEntry(widget.initialMinor);

  @override
  void dispose() {
    _entry.dispose();
    super.dispose();
  }

  void _submit() {
    if (_entry.minor > 0) Navigator.of(context).pop(_entry.minor);
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (widget.message != null) ...[
        Text(
          widget.message!,
          style: AppType.body2.copyWith(
            color: AppColors.of(context).textSecondary,
          ),
        ),
        const SizedBox(height: 16),
      ],
      Center(child: AmountDisplay(entry: _entry, hero: true)),
      const SizedBox(height: 16),
      AmountKeypad(entry: _entry, onSheet: true, onSubmit: _submit),
      const SizedBox(height: 16),
      ListenableBuilder(
        listenable: _entry,
        builder: (context, _) => AppButton(
          label: widget.action ?? AppLocalizations.of(context).save,
          raised: true,
          onPressed: _entry.minor > 0 ? _submit : null,
        ),
      ),
    ],
  );
}

Future<void> moveMoney(
  BuildContext context,
  PeriodSummary summary, {
  required bool withdraw,
}) async {
  final l10n = AppLocalizations.of(context);
  final state = context.read<BudgetState>();
  final messenger = ScaffoldMessenger.of(context);
  final period = summary.period;
  final amount = await askAmount(
    context,
    title: withdraw ? l10n.withdraw : l10n.transferFromWallet,
    message: withdraw
        ? _withdrawHint(l10n, state, summary, context.read<AuthState>().email)
        : l10n.transferHint(formatExact(state.wallet.balanceMinor)),
    action: withdraw ? l10n.withdraw : l10n.transfer,
  );
  if (amount == null || amount <= 0 || !context.mounted) return;
  MoveOutcome? outcome;
  if (withdraw) {
    await attemptMoney(
      context,
      () async => outcome = await state.change(
        (repo) => repo.withdraw(period.id, amount),
      ),
    );
  } else {
    outcome = await transferWithTopUp(context, state, period.id, amount);
  }
  if (outcome == null) return;
  Haptics.success();
  if (outcome!.usedUnconfirmed) {
    showMessage(messenger, l10n.usedUnconfirmed, warning: true);
  } else if (outcome!.plansExceedBalance) {
    showMessage(messenger, l10n.plansExceedBalance, warning: true);
  }
}

String _withdrawHint(
  AppLocalizations l10n,
  BudgetState state,
  PeriodSummary summary,
  String? email,
) {
  final me = state.memberWith(email);
  final share =
      summary.shares
          .where((s) => s.userId == me?.userId)
          .firstOrNull
          ?.shareMinor ??
      0;
  final most = max(0, min(share, summary.balanceMinor));
  return [
    l10n.withdrawHint(formatExact(most)),
    if (summary.nobodyLeftMinor > 0)
      l10n.withdrawNobodys(formatExact(summary.nobodyLeftMinor)),
  ].join(' ');
}
