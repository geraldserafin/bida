import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../state/budget_state.dart';
import '../../theme/app_theme.dart';
import '../../util/money_format.dart';
import '../../util/money_steps.dart';
import '../../widgets/app_button.dart';
import '../../widgets/labeled_field.dart';
import '../../widgets/surface_card.dart';

/// "Do załatwienia" (F34): what the app start could not do on its own, one
/// button per item instead of a row of dialogs.
class TodoCard extends StatelessWidget {
  const TodoCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = context.watch<BudgetState>();
    if (state.todo.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          l10n.todoTitle,
          count: state.todo.length,
          icon: AppIcons.warning,
          iconColor: AppColors.of(context).warning,
        ),
        for (final (i, item) in state.todo.indexed) ...[
          if (i > 0) const SizedBox(height: 12),
          _TodoRow(item: item),
        ],
      ],
    );
  }
}

class _TodoRow extends StatelessWidget {
  const _TodoRow({required this.item});
  final TodoItem item;

  String _text(AppLocalizations l10n) {
    final what = item.title ?? '';
    final amount = formatMinor(item.amountMinor);
    return switch (item.kind) {
      TodoKind.incomeEstimate => l10n.todoIncomeEstimate(what, amount),
      TodoKind.transferNoMoney => l10n.todoTransferNoMoney(what, amount),
      TodoKind.expenseNotFit => l10n.todoExpenseNotFit(what, amount),
      TodoKind.expenseEstimate => l10n.todoExpenseEstimate(what, amount),
      TodoKind.expenseMissed => l10n.todoExpenseMissed(what, amount),
    };
  }

  String _action(AppLocalizations l10n) => switch (item.kind) {
    TodoKind.incomeEstimate ||
    TodoKind.expenseEstimate => l10n.todoConfirmAmount,
    TodoKind.transferNoMoney => l10n.todoTransfer,
    TodoKind.expenseNotFit || TodoKind.expenseMissed => l10n.todoAddExpense,
  };

  Future<void> _resolve(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final state = context.read<BudgetState>();
    final amount = await askAmount(
      context,
      title: _action(l10n),
      message: _text(l10n),
      initialMinor: item.amountMinor,
      action: l10n.todoDo,
    );
    if (amount == null || amount <= 0 || !context.mounted) return;
    final repo = state.repository;
    final bool done;
    if (item.kind == TodoKind.incomeEstimate) {
      done = await sendWithCorrection(
        context,
        state.households,
        (correction) => repo.resolveTodo(
          item.id,
          amountMinor: amount,
          correction: correction,
        ),
      );
    } else if (item.kind == TodoKind.transferNoMoney) {
      done = await attemptMoney(
        context,
        () => repo.resolveTodo(item.id, amountMinor: amount),
      );
    } else {
      done =
          await sendWithSteps(context, amount, (decision) async {
            await repo.resolveTodo(
              item.id,
              amountMinor: amount,
              decision: decision,
            );
            return true;
          }) ==
          true;
    }
    if (done) await state.refresh();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = AppColors.of(context);
    final state = context.read<BudgetState>();
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (item.householdName != null) ...[
            Text(
              item.householdName!,
              style: AppType.caption.copyWith(color: c.textSecondary),
            ),
            const SizedBox(height: 4),
          ],
          Text(_text(l10n), style: AppType.body2.copyWith(color: c.text)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              SmallButton(
                label: _action(l10n),
                onPressed: () => _resolve(context),
              ),
              SmallButton(
                label: l10n.todoDismiss,
                outlined: true,
                onPressed: () => attemptMoney(
                  context,
                  () => state.change((repo) => repo.dismissTodo(item.id)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
