import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../state/budget_state.dart';
import '../../widgets/bottom_menu.dart';
import '../dashboard/dashboard_screen.dart';
import '../history/history_screen.dart';
import '../household/household_screen.dart';
import '../recurring/recurring_rules_screen.dart';

/// The four tabs of the bottom menu. Each keeps its state (scroll position,
/// filters) while another one is shown.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => HomeShellState();
}

class HomeShellState extends State<HomeShell> {
  AppTab _tab = AppTab.dashboard;

  /// Shows [tab], e.g. the household when it is tapped on the dashboard.
  void select(AppTab tab) => setState(() => _tab = tab);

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
        body: IndexedStack(
          index: _tab.index,
          children: const [
            DashboardScreen(),
            HistoryScreen(),
            RecurringRulesScreen(),
            HouseholdScreen(),
          ],
        ),
        bottomNavigationBar: hasHouseholds
            ? BottomMenu(current: _tab, onSelect: select)
            : null,
      ),
    );
  }
}
