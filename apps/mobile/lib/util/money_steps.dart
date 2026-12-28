import 'package:flutter/material.dart';

import '../data/api_exception.dart';
import '../l10n/app_localizations.dart';
import '../models/models.dart';
import '../state/budget_state.dart';
import '../theme/app_theme.dart';
import '../widgets/app_button.dart';
import '../widgets/labeled_field.dart';
import '../widgets/surface_card.dart';
import 'api_errors.dart';
import 'amounts.dart';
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
                ? l10n.stepPlanPartlyBody(formatMinor(short), formatMinor(free))
                : l10n.stepPlanTooSmallBody(formatMinor(short)),
            options: [
              if (transfer > 0)
                (l10n.stepBringAndRaise(formatMinor(transfer)), 'bring'),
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
            body: l10n.stepNotEnoughBody(formatMinor(error.balanceMinor ?? 0)),
            options: [(l10n.stepBring(formatMinor(transfer)), 'bring')],
          );
          if (choice == null) return null;
          decision = Decision(raisePlan: true, transferMinor: transfer);
        case 'WalletWouldGoNegative':
          final ok = await _confirm(
            context,
            title: l10n.stepWalletNegativeTitle,
            body: l10n.stepWalletNegativeBody(
              formatMinor((error.walletMinor ?? 0) - (error.neededMinor ?? 0)),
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
      body: l10n.correctionBody(formatMinor(error.neededMinor ?? 0)),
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
}) async =>
    await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        final l10n = AppLocalizations.of(ctx);
        final c = AppColors.of(ctx);
        final missing = formatMinor(amountMinor - walletMinor);
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CircleAvatar(
                  radius: 32,
                  backgroundColor: c.surface2,
                  child: Icon(
                    Icons.account_balance_wallet_outlined,
                    size: 30,
                    color: c.warning,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.topUpTitle(missing),
                  textAlign: TextAlign.center,
                  style: Theme.of(ctx).textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.topUpBody,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: c.textMuted),
                ),
                const SizedBox(height: 16),
                SurfaceCard(
                  child: Column(
                    children: [
                      ValueRow(
                        label: l10n.topUpDeposit,
                        value: formatMinor(amountMinor),
                      ),
                      const SizedBox(height: 8),
                      ValueRow(
                        label: l10n.walletBalance,
                        value: formatMinor(walletMinor),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                AppButton(
                  label: l10n.topUpAction(missing),
                  onPressed: () => Navigator.of(ctx).pop(true),
                ),
                const SizedBox(height: 8),
                AppButton(
                  label: l10n.cancel,
                  kind: ButtonKind.secondary,
                  onPressed: () => Navigator.of(ctx).pop(false),
                ),
              ],
            ),
          ),
        );
      },
    ) ==
    true;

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

void Function(String message) _reporter(BuildContext context) {
  if (ModalRoute.of(context) is! PopupRoute) {
    final messenger = ScaffoldMessenger.of(context);
    return (message) =>
        messenger.showSnackBar(SnackBar(content: Text(message)));
  }
  return (message) {
    if (!context.mounted) return;
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        content: Text(message),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(MaterialLocalizations.of(ctx).okButtonLabel),
          ),
        ],
      ),
    );
  };
}

/// What a refusal of the money rules means, in words; the generic message
/// for the others.
String moneyErrorMessage(AppLocalizations l10n, ApiException error) =>
    switch (error.tag) {
      'NotEnoughMoney' => l10n.errNotEnoughMoney(
        formatMinor(error.availableMinor ?? 0),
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
              (e) => '${e.name} (${e.household}): ${formatMinor(e.shareMinor)}',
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
}) => showDialog<String>(
  context: context,
  builder: (ctx) => AlertDialog(
    title: Text(title),
    content: Text(body),
    actionsOverflowDirection: VerticalDirection.down,
    actionsOverflowButtonSpacing: 8,
    actions: [
      TextButton(
        onPressed: () => Navigator.of(ctx).pop(),
        child: Text(AppLocalizations.of(ctx).cancel),
      ),
      for (final (label, value) in options)
        FilledButton(
          onPressed: () => Navigator.of(ctx).pop(value),
          child: Text(label),
        ),
    ],
  ),
);

Future<bool> _confirm(
  BuildContext context, {
  required String title,
  required String body,
  required String action,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(AppLocalizations.of(ctx).cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(action),
          ),
        ],
      ),
    ) ==
    true;

/// Asks before something that cannot be taken back.
Future<bool> confirmDanger(
  BuildContext context, {
  required String title,
  required String body,
  required String action,
}) => _confirm(context, title: title, body: body, action: action);

/// Asks for an amount in złoty; returns it in grosze.
Future<int?> askAmount(
  BuildContext context, {
  required String title,
  String? message,
  int? initialMinor,
  String? action,
}) async {
  final controller = TextEditingController(
    // nothing yet (or nothing planned): an empty field, not "0,00"
    text: initialMinor == null || initialMinor == 0
        ? ''
        : (initialMinor / 100).toStringAsFixed(2).replaceAll('.', ','),
  );
  final l10n = AppLocalizations.of(context);
  String? error;
  final result = await showDialog<int>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) => AlertDialog(
        title: Text(title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (message != null) ...[Text(message), const SizedBox(height: 12)],
            TextField(
              controller: controller,
              autofocus: true,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                suffixText: 'zł',
                labelText: l10n.amount,
                hintText: '0',
                errorText: error,
                errorMaxLines: 3,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () {
              final problem = amountProblem(l10n, controller.text);
              if (problem != null) {
                setState(() => error = problem);
                return;
              }
              Navigator.of(ctx).pop(parseMinor(controller.text));
            },
            child: Text(action ?? l10n.save),
          ),
        ],
      ),
    ),
  );
  return result;
}
