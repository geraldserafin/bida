import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../state/auth_state.dart';
import '../../state/budget_state.dart';
import '../../util/api_errors.dart';
import '../../theme/app_theme.dart';
import '../../util/money_format.dart';
import '../../util/money_steps.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_dialog.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/app_sheet.dart';
import '../../widgets/category_tile.dart';
import '../../widgets/messages.dart';
import '../../widgets/remote_data.dart';
import '../../widgets/screen_header.dart';
import '../../widgets/settings_row.dart';
import '../../widgets/transaction_row.dart';

/// The members of the household with their roles and shares (F14). Owners
/// give and take the owner role (F22), freeze and remove members (F36) and
/// invite people (F13); anybody leaves.
class MembersScreen extends StatelessWidget {
  const MembersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = AppColors.of(context);
    final state = context.watch<BudgetState>();
    final household = state.household;
    if (household == null) return const SizedBox.shrink();
    final owner = household.isOwner;
    final me = context.watch<AuthState>().email;
    return AppScaffold(
      topBar: FormTopBar(title: l10n.members, where: household.name),
      actions: [
        if (owner)
          AppButton(
            label: l10n.invite,
            icon: AppIcons.personAdd,
            onPressed: () => _invite(context, household),
          ),
      ],
      body: ListView(
        padding: pagePadding(context, actions: owner),
        children: [
          ListCard(
            children: [
              for (final (i, m) in state.members.indexed)
                _MemberRow(
                  member: m,
                  color: _memberColors[i % _memberColors.length],
                  trailing: owner && m.email != me
                      ? SheetMenuButton<String>(
                          title: m.displayName,
                          onSelected: (a) => _act(context, household, m, a),
                          options: [
                            SheetOption(
                              'role',
                              m.role == Role.owner
                                  ? l10n.takeOwner
                                  : l10n.makeOwner,
                              leading: const Icon(AppIcons.shieldPerson),
                            ),
                            SheetOption(
                              'freeze',
                              m.frozen ? l10n.unfreeze : l10n.freeze,
                              leading: const Icon(AppIcons.acUnit),
                            ),
                            SheetOption(
                              'remove',
                              l10n.removeMember,
                              danger: true,
                              leading: Icon(
                                AppIcons.personRemove,
                                color: c.danger,
                              ),
                            ),
                          ],
                        )
                      : null,
                ),
            ],
          ),
          if (owner)
            RemoteData<List<Invitation>>(
              inList: true,
              version: state.version,
              load: () => state.repository.householdInvitations(household.id),
              builder: (context, invitations) => invitations.isEmpty
                  ? const SizedBox.shrink()
                  : Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: RowGroup(
                        children: [
                          for (final i in invitations)
                            SettingsRow(
                              icon: AppIcons.mail,
                              title: i.email,
                              subtitle: l10n.invitationPending,
                              trailing: IconButton(
                                tooltip: l10n.revoke,
                                icon: const Icon(AppIcons.close),
                                onPressed: () => attemptMoney(
                                  context,
                                  () => state.change(
                                    (repo) => repo.revokeInvitation(
                                      household.id,
                                      i.id,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
            ),
          const SizedBox(height: 32),
          RowGroup(
            children: [
              SettingsRow(
                icon: AppIcons.logout,
                title: l10n.leaveHousehold,
                danger: true,
                onTap: () => _leave(context, household),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _act(
    BuildContext context,
    Household household,
    Member m,
    String action,
  ) async {
    final l10n = AppLocalizations.of(context);
    final state = context.read<BudgetState>();
    switch (action) {
      case 'role':
        final yes = await confirmDanger(
          context,
          title: l10n.changeRoleTitle,
          body: l10n.roleConfirm(m.displayName),
          action: m.role == Role.owner ? l10n.takeOwner : l10n.makeOwner,
          danger: false,
        );
        if (!yes || !context.mounted) return;
        await attemptMoney(
          context,
          () => state.change(
            (repo) => repo.setRole(
              household.id,
              m.userId,
              m.role == Role.owner ? Role.member : Role.owner,
            ),
          ),
        );
      case 'freeze':
        if (!m.frozen) {
          final yes = await confirmDanger(
            context,
            title: l10n.freezeTitle,
            body: l10n.freezeConfirm(m.displayName),
            action: l10n.freeze,
            danger: false,
          );
          if (!yes || !context.mounted) return;
        }
        await attemptMoney(
          context,
          () => state.change(
            (repo) => repo.setFrozen(household.id, m.userId, !m.frozen),
          ),
        );
      case 'remove':
        final yes = await confirmDanger(
          context,
          title: l10n.removeMemberTitle,
          body: l10n.removeMemberConfirm(m.displayName),
          action: l10n.removeMember,
        );
        if (!yes || !context.mounted) return;
        await attemptMoney(
          context,
          () =>
              state.change((repo) => repo.removeMember(household.id, m.userId)),
        );
    }
  }

  Future<void> _invite(BuildContext context, Household household) async {
    final l10n = AppLocalizations.of(context);
    final state = context.read<BudgetState>();
    final messenger = ScaffoldMessenger.of(context);
    final address = await askText(
      context,
      title: l10n.invite,
      label: l10n.email,
      hint: l10n.emailHint,
      action: l10n.send,
      keyboardType: TextInputType.emailAddress,
      problem: (text) =>
          emailPattern.hasMatch(text) ? null : l10n.enterValidEmail,
    );
    if (address == null || !context.mounted) return;
    final sent = await attemptMoney(
      context,
      () => state.change((repo) => repo.invite(household.id, address)),
    );
    if (!sent) return;
    showMessage(messenger, l10n.inviteSent(address));
  }

  Future<bool> _evenOut(BuildContext context, Household household) async {
    final l10n = AppLocalizations.of(context);
    final state = context.read<BudgetState>();
    final share =
        state.memberWith(context.read<AuthState>().email)?.shareMinor ?? 0;
    if (share >= 0) return true;
    final amount = formatExact(-share);
    final pay = await confirmDanger(
      context,
      title: l10n.evenOutTitle,
      body: l10n.evenOutBody(amount),
      action: l10n.evenOutAction(amount),
      danger: false,
    );
    if (!pay || !context.mounted) return false;
    final outcome = await transferWithTopUp(
      context,
      state,
      household.current.id,
      -share,
    );
    return outcome != null;
  }

  /// F36: the dialog offers to take the shares back to the wallet.
  Future<void> _leave(BuildContext context, Household household) async {
    final l10n = AppLocalizations.of(context);
    final state = context.read<BudgetState>();
    if (!await _evenOut(context, household) || !context.mounted) return;
    final choice = await showAppDialog<bool>(
      context,
      title: l10n.leaveTitle,
      body: l10n.leaveBody(household.name),
      choices: [
        DialogChoice(true, l10n.leaveWithdraw, kind: ButtonKind.primary),
        DialogChoice(false, l10n.leaveKeepShares),
      ],
    );
    if (choice == null || !context.mounted) return;
    final navigator = Navigator.of(context);
    final ok = await attemptMoney(
      context,
      () => state.leaveHousehold(household.id, withdraw: choice),
    );
    if (ok) navigator.pop();
  }
}

const _memberColors = [
  CategoryColors.cornflower,
  CategoryColors.sea,
  CategoryColors.orchid,
  CategoryColors.gold,
  CategoryColors.rose,
  CategoryColors.cyan,
];

class _MemberRow extends StatelessWidget {
  const _MemberRow({
    required this.member,
    required this.color,
    required this.trailing,
  });

  final Member member;
  final Color color;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = AppColors.of(context);
    final m = member;
    final negative = m.shareMinor < 0;
    return ListRow(
      child: Row(
        children: [
          CategoryTile(color: color, icon: AppIcons.person),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  m.displayName,
                  style: AppType.body1Strong.copyWith(color: c.text),
                ),
                const SizedBox(height: 2),
                Text(
                  [
                    m.role == Role.owner ? l10n.roleOwner : l10n.roleMember,
                    if (m.frozen) l10n.frozen,
                  ].join(' · '),
                  style: AppType.caption.copyWith(color: c.textSecondary),
                ),
                Row(
                  children: [
                    if (negative) ...[
                      Icon(AppIcons.error, size: 16, fill: 1, color: c.danger),
                      const SizedBox(width: 4),
                    ],
                    Flexible(
                      child: Text(
                        l10n.shareOf(formatMinor(m.shareMinor)),
                        style: AppType.caption.copyWith(
                          color: negative ? c.danger : c.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}
