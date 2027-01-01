import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../state/budget_state.dart';
import '../../theme/app_theme.dart';
import '../../util/haptics.dart';
import '../../util/money_steps.dart';
import '../../widgets/app_sheet.dart';
import '../../widgets/bottom_menu.dart';
import '../add_expense/add_expense_screen.dart';
import '../dashboard/dashboard_screen.dart';
import '../history/history_screen.dart';
import '../household/household_screen.dart';
import '../recurring/recurring_rules_screen.dart';
import '../wallet/wallet_screen.dart';

enum _Add { expense, income, transfer }

/// The four tabs of the bottom menu. Each keeps its state (scroll position,
/// filters) while another one is shown.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => HomeShellState();
}

class HomeShellState extends State<HomeShell> {
  AppTab _tab = AppTab.dashboard;
  final _scroll = {for (final tab in AppTab.values) tab: ScrollController()};

  static const _screens = [
    DashboardScreen(),
    HistoryScreen(),
    RecurringRulesScreen(),
    HouseholdScreen(),
  ];

  @override
  void dispose() {
    for (final c in _scroll.values) {
      c.dispose();
    }
    super.dispose();
  }

  /// Shows [tab], e.g. the household when it is tapped on the dashboard.
  void select(AppTab tab) {
    if (tab != _tab) {
      setState(() => _tab = tab);
      return;
    }
    final controller = _scroll[tab]!;
    if (!controller.hasClients) return;
    AppMotion.reduced(context)
        ? controller.jumpTo(0)
        : controller.animateTo(
            0,
            duration: AppMotion.d300,
            curve: AppMotion.standard,
          );
  }

  void _addExpense() => openExpense(context);

  Future<void> _addMenu() async {
    Haptics.medium();
    final l10n = AppLocalizations.of(context);
    final summary = context.read<BudgetState>().currentSummary;
    final chosen = await chooseFromSheet<_Add>(
      context,
      title: l10n.addWhat,
      options: [
        SheetOption(
          _Add.expense,
          l10n.expense,
          leading: const Icon(AppIcons.arrowUpward),
        ),
        SheetOption(
          _Add.income,
          l10n.income,
          leading: const Icon(AppIcons.arrowDownward),
        ),
        if (summary != null)
          SheetOption(
            _Add.transfer,
            l10n.transferFromWallet,
            leading: const Icon(AppIcons.swapHoriz),
          ),
      ],
    );
    if (!mounted) return;
    switch (chosen) {
      case _Add.expense:
        _addExpense();
      case _Add.income:
        await showIncomeSheet(context);
      case _Add.transfer:
        await moveMoney(context, summary!, withdraw: false);
      case null:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<BudgetState>();
    final hasHouseholds = state.households.isNotEmpty;
    if (!hasHouseholds && _tab != AppTab.dashboard) {
      _tab = AppTab.dashboard;
    }
    // back from another tab goes to the dashboard first, not out of the app
    return PopScope(
      canPop: _tab == AppTab.dashboard,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) select(AppTab.dashboard);
      },
      child: Scaffold(
        extendBody: true,
        resizeToAvoidBottomInset: false,
        backgroundColor: Brand.night,
        bottomNavigationBar: hasHouseholds
            ? BottomMenu(
                current: _tab,
                onSelect: select,
                onAdd: _addExpense,
                onAddMenu: _addMenu,
              )
            : null,
        body: IndexedStack(
          index: _tab.index,
          children: [
            for (final (i, screen) in _screens.indexed)
              HeroMode(
                enabled: i == _tab.index,
                child: PrimaryScrollController(
                  controller: _scroll[AppTab.values[i]]!,
                  child: screen,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
