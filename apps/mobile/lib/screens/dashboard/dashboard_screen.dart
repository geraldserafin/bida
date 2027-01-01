import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../state/budget_state.dart';
import '../../theme/app_theme.dart';
import '../../util/dates.dart';
import '../../util/money_format.dart';
import '../../util/money_steps.dart';
import '../../widgets/amount_text.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/backdrop.dart';
import '../../widgets/bottom_menu.dart';
import '../../widgets/category_tile.dart';
import '../../widgets/error_view.dart';
import '../../widgets/labeled_field.dart';
import '../../widgets/pressable.dart';
import '../../widgets/screen_header.dart';
import '../../widgets/skeleton.dart';
import '../../widgets/sky_screen.dart';
import '../../widgets/sky_widgets.dart';
import '../../widgets/surface_card.dart';
import '../home/home_shell.dart';
import '../settings/settings_screen.dart';
import '../setup_wizard/setup_wizard_screen.dart';
import '../summary/closed_summary_screen.dart';
import '../wallet/wallet_screen.dart';
import 'todo_card.dart';

/// Home tab ("Pulpit"): the wallet as of today, the to-do list, and the
/// households over the range chosen in the settings (F38).
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  bool _showingSummary = false;

  /// The happy event (F35): each closed period once, after the app start.
  void _showSummaries(BudgetState state) {
    if (_showingSummary || state.unseenSummaries.isEmpty) return;
    _showingSummary = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final summary = state.unseenSummaries.first;
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ClosedSummaryScreen(summary: summary),
        ),
      );
      await state.summarySeen(summary);
      _showingSummary = false;
      if (mounted) _showSummaries(state);
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<BudgetState>();
    if (!state.isLoading && state.loadError == null) _showSummaries(state);

    if (state.isLoading) {
      return const AppScaffold(body: SafeArea(child: LoadingRows(hero: true)));
    }
    final loadError = state.loadError;
    if (loadError != null) {
      return AppScaffold(
        body: SafeArea(
          child: ErrorView(error: loadError, onRetry: state.load),
        ),
      );
    }
    if (state.households.isEmpty) return const _SetUpPrompt();
    return _Overview(state: state);
  }
}

void _openSettings(BuildContext context) => Navigator.of(
  context,
).push(MaterialPageRoute<void>(builder: (_) => const SettingsScreen()));

/// Before there is a household: the invitations, and the set-up wizard.
class _SetUpPrompt extends StatelessWidget {
  const _SetUpPrompt();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SkyScreen(
      top: [
        Row(
          children: [
            const LogoWithName(),
            const Spacer(),
            IconButton(
              tooltip: l10n.settings,
              icon: const Icon(AppIcons.settings, color: SkyColors.text),
              onPressed: () => _openSettings(context),
            ),
          ],
        ),
        const SizedBox(height: 40),
        Semantics(
          header: true,
          child: Text(
            l10n.wizardStartTitle,
            style: AppType.title1.copyWith(color: SkyColors.text),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          l10n.wizardStartBody,
          style: AppType.body2.copyWith(color: SkyColors.textSecondary),
        ),
        const SizedBox(height: 24),
        const InvitationsCard(onSky: true),
      ],
      buttonFrom: 0.52,
      buttons: [
        SkyButton(
          label: l10n.wizardStart,
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const SetupWizardScreen()),
          ),
        ),
      ],
    );
  }
}

class _Overview extends StatelessWidget {
  const _Overview({required this.state});
  final BudgetState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = AppColors.of(context);
    final range = state.dashboardRange;
    final hidden = state.settings.hideAmounts;
    final households =
        state.overview?.households ?? const <HouseholdOverview>[];
    return TabPage(
      title: l10n.dashboard,
      onRefresh: state.load,
      actions: [
        IconButton(
          tooltip: hidden ? l10n.showAmounts : l10n.hideAmounts,
          isSelected: hidden,
          style: hidden
              ? IconButton.styleFrom(
                  backgroundColor: c.primaryContainer,
                  foregroundColor: c.onPrimaryContainer,
                )
              : null,
          icon: Icon(
            hidden ? AppIcons.visibilityOff : AppIcons.visibility,
            fill: hidden ? 1 : 0,
            color: hidden ? c.onPrimaryContainer : null,
          ),
          onPressed: state.toggleAmounts,
        ),
        IconButton(
          tooltip: l10n.settings,
          icon: const Icon(AppIcons.settings),
          onPressed: () => _openSettings(context),
        ),
      ],
      children: [
        _WalletHero(wallet: state.wallet),
        const InvitationsCard(),
        const TodoCard(),
        SectionHeader(l10n.householdsTitle),
        Text(
          formatRange(range.start, range.end),
          style: AppType.caption.copyWith(color: c.textSecondary),
        ),
        const SizedBox(height: 12),
        for (final (i, h) in households.indexed) ...[
          if (i > 0) const SizedBox(height: 12),
          _HouseholdCard(household: h),
        ],
      ],
    );
  }
}

class _WalletHero extends StatelessWidget {
  const _WalletHero({required this.wallet});
  final Wallet wallet;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = AppColors.of(context);
    return Pressable(
      scale: 0.98,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.m),
      ),
      semanticLabel: [
        '${l10n.wallet}: ${spokenMinor(wallet.balanceMinor)}',
        if (wallet.unconfirmedMinor > 0)
          l10n.walletUnconfirmed(spokenMinor(wallet.unconfirmedMinor)),
        if (wallet.negative) l10n.walletNegativeHint,
      ].join('. '),
      onTap: () => Navigator.of(
        context,
      ).push(MaterialPageRoute<void>(builder: (_) => const WalletScreen())),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                if (wallet.negative) ...[
                  Icon(AppIcons.error, size: 16, fill: 1, color: c.danger),
                  const SizedBox(width: 4),
                ],
                Text(
                  l10n.wallet,
                  style: AppType.body2.copyWith(color: c.textSecondary),
                ),
                const SizedBox(width: 4),
                Icon(AppIcons.chevronRight, size: 20, color: c.textSecondary),
              ],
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
              const SizedBox(height: 4),
              Text(
                l10n.walletNegativeHint,
                style: AppType.body2.copyWith(color: c.textSecondary),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _HouseholdCard extends StatelessWidget {
  const _HouseholdCard({required this.household});
  final HouseholdOverview household;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = AppColors.of(context);
    final over = household.freeMinor < 0;
    return SurfaceCard(
      semanticLabel: [
        household.name,
        '${l10n.piggyBalance}: ${spokenMinor(household.balanceMinor)}',
        l10n.householdSpentInRange(spokenMinor(household.spentMinor)),
        over
            ? l10n.plansExceedBalance
            : l10n.freeMoney(spokenMinor(household.freeMinor)),
      ].join(', '),
      onTap: () async {
        await context.read<BudgetState>().selectHousehold(household.id);
        if (!context.mounted) return;
        context.findAncestorStateOfType<HomeShellState>()?.select(
          AppTab.household,
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              CategoryTile(color: c.data, icon: AppIcons.home),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  household.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppType.title3.copyWith(color: c.text),
                ),
              ),
              const SizedBox(width: 12),
              AmountText(household.balanceMinor),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            l10n.householdSpentInRange(formatMinor(household.spentMinor)),
            style: AppType.caption.copyWith(color: c.textSecondary),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              if (over) ...[
                Icon(AppIcons.warning, size: 16, fill: 1, color: c.warning),
                const SizedBox(width: 4),
              ],
              Expanded(
                child: Text(
                  over
                      ? l10n.plansExceedBalance
                      : l10n.freeMoney(formatMinor(household.freeMinor)),
                  style: AppType.caption.copyWith(
                    color: over ? c.warning : c.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Invitations to households waiting for the user's answer (F13).
class InvitationsCard extends StatelessWidget {
  const InvitationsCard({super.key, this.onSky = false});

  final bool onSky;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = AppColors.of(context);
    final state = context.watch<BudgetState>();
    if (state.invitations.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final i in state.invitations)
          Padding(
            padding: EdgeInsets.only(top: onSky ? 0 : 16, bottom: 12),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: onSky ? Brand.violet : c.infoContainer,
                borderRadius: BorderRadius.circular(AppRadius.l),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.invitationTo(i.householdName),
                      style: AppType.body1Strong.copyWith(color: c.text),
                    ),
                    if (i.invitedBy != null)
                      Text(
                        l10n.invitedBy(i.invitedBy!),
                        style: AppType.body2.copyWith(color: c.textSecondary),
                      ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [
                        SmallButton(
                          label: l10n.accept,
                          onPressed: () => attemptMoney(
                            context,
                            () => state.acceptInvitation(i.id),
                          ),
                        ),
                        SmallButton(
                          label: l10n.decline,
                          outlined: true,
                          onPressed: () => attemptMoney(
                            context,
                            () => state.change(
                              (repo) => repo.declineInvitation(i.id),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
