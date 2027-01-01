import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../state/budget_state.dart';
import '../../theme/app_theme.dart';
import '../../util/dates.dart';
import '../../util/money_format.dart';
import '../../util/money_steps.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/app_sheet.dart';
import '../../widgets/date_field.dart';
import '../../widgets/messages.dart';
import '../../widgets/screen_header.dart';
import '../../widgets/settings_row.dart';
import '../setup_wizard/cycle_picker.dart';

/// What owners change about a household (F06, F24): its name, its cycle of
/// periods, the end of the current period; and deleting it.
class HouseholdSettingsScreen extends StatelessWidget {
  const HouseholdSettingsScreen({super.key, required this.household});
  final Household household;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = context.watch<BudgetState>();
    final h =
        state.households.where((x) => x.id == household.id).firstOrNull ??
        household;
    final owner = h.isOwner;
    return AppScaffold(
      topBar: FormTopBar(title: l10n.householdSettings),
      body: ListView(
        padding: pagePadding(context),
        children: [
          RowGroup(
            children: [
              SettingsRow(
                title: l10n.name,
                value: h.name,
                onTap: owner ? () => _rename(context, h) : null,
              ),
              SettingsRow(
                title: l10n.cycle,
                value: cycleLabel(l10n, h.cycle),
                onTap: owner ? () => _chooseCycle(context, h) : null,
              ),
              SettingsRow(
                title: l10n.currentPeriodEnd,
                value: formatDay(h.current.endsOn),
                onTap: owner ? () => _chooseEnd(context, h) : null,
              ),
            ],
          ),
          if (owner) ...[
            const SizedBox(height: 32),
            RowGroup(
              children: [
                SettingsRow(
                  icon: AppIcons.delete,
                  title: l10n.deleteHousehold,
                  subtitle: state.members.any((m) => m.shareMinor < 0)
                      ? l10n.deleteHouseholdHint
                      : null,
                  danger: true,
                  onTap: () => _delete(context, h),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _chooseCycle(BuildContext context, Household h) async {
    final cycle = await showCyclePicker(
      context,
      h.cycle,
      weeksFrom: h.current.endsOn.add(const Duration(days: 1)),
    );
    if (cycle == null || !context.mounted) return;
    await _setCycle(context, h, cycle);
  }

  Future<void> _chooseEnd(BuildContext context, Household h) async {
    final state = context.read<BudgetState>();
    final now = DateTime.now();
    final picked = await pickDay(
      context,
      title: AppLocalizations.of(context).currentPeriodEnd,
      initial: h.current.endsOn,
      first: now,
      last:
          h.next?.endsOn.subtract(const Duration(days: 1)) ??
          DateTime(now.year + 2),
    );
    if (picked == null || !context.mounted) return;
    await attemptMoney(
      context,
      () => state.change((repo) => repo.setPeriodEnd(h.current.id, picked)),
    );
  }

  Future<void> _delete(BuildContext context, Household h) async {
    final l10n = AppLocalizations.of(context);
    final state = context.read<BudgetState>();
    var lost = 0;
    final counted = await attemptMoney(
      context,
      () async => lost = await _nobodysMoney(state, h),
    );
    if (!counted || !context.mounted) return;
    final yes = await confirmDanger(
      context,
      title: l10n.deleteHouseholdTitle,
      body: [
        l10n.deleteHouseholdConfirm(h.name),
        if (lost > 0) l10n.deleteHouseholdLost(formatExact(lost)),
      ].join(' '),
      action: l10n.deleteHousehold,
    );
    if (!yes || !context.mounted) return;
    final navigator = Navigator.of(context);
    final ok = await attemptMoney(context, () => state.deleteHousehold(h.id));
    if (ok) navigator.pop();
  }

  Future<int> _nobodysMoney(BudgetState state, Household h) async {
    if (h.memberCount == 1) return 0;
    var total = 0;
    for (final period in [h.current, ?h.next]) {
      total += (await state.repository.periodSummary(
        period.id,
      )).nobodyLeftMinor;
    }
    return total;
  }

  Future<void> _setCycle(BuildContext context, Household h, Cycle cycle) async {
    final l10n = AppLocalizations.of(context);
    final state = context.read<BudgetState>();
    final messenger = ScaffoldMessenger.of(context);
    final next = h.next;
    if (next != null) {
      final sure = await confirmDanger(
        context,
        title: l10n.cycle,
        body: l10n.cycleMovesNext(
          formatDay(next.startsOn),
          formatDay(next.endsOn),
        ),
        action: l10n.change,
        danger: false,
      );
      if (!sure || !context.mounted) return;
    }
    final ok = await attemptMoney(
      context,
      () => state.change((repo) => repo.setCycle(h.id, cycle)),
    );
    final moved = state.households.where((x) => x.id == h.id).firstOrNull?.next;
    if (!ok || next == null || moved == null) return;
    showMessage(
      messenger,
      l10n.cycleMovedNext(formatDay(moved.startsOn), formatDay(moved.endsOn)),
    );
  }

  Future<void> _rename(BuildContext context, Household h) async {
    final l10n = AppLocalizations.of(context);
    final state = context.read<BudgetState>();
    final text = await askText(
      context,
      title: l10n.name,
      label: l10n.name,
      initial: h.name,
      action: l10n.save,
      maxLength: 50,
      problem: (text) {
        if (text.isEmpty) return l10n.enterName;
        final taken = state.households.any(
          (x) => x.id != h.id && x.name.toLowerCase() == text.toLowerCase(),
        );
        return taken ? l10n.householdNameTaken : null;
      },
    );
    if (text == null || !context.mounted) return;
    await attemptMoney(
      context,
      () => state.change((repo) => repo.renameHousehold(h.id, text)),
    );
  }
}
