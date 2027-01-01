import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'backdrop.dart';

class AppScaffold extends StatelessWidget {
  const AppScaffold({
    super.key,
    required this.body,
    this.topBar,
    this.actions = const [],
  });

  final PreferredSizeWidget? topBar;
  final Widget body;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => NightBackground(
    child: Scaffold(
      backgroundColor: Colors.transparent,
      appBar: topBar,
      bottomNavigationBar: actions.isEmpty
          ? null
          : BottomActions(children: actions),
      body: actions.isEmpty
          ? body
          : Stack(
              fit: StackFit.expand,
              children: [
                body,
                const Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  height: 24,
                  child: IgnorePointer(child: _Fade()),
                ),
              ],
            ),
    ),
  );
}

class _Fade extends StatelessWidget {
  const _Fade();

  @override
  Widget build(BuildContext context) => const DecoratedBox(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0x00110D24), Color(0xB3110D24), Brand.nightEnd],
        stops: [0, 0.5, 1],
      ),
    ),
  );
}

class BottomActions extends StatelessWidget {
  const BottomActions({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    final margin = screenMargin(context);
    return ColoredBox(
      color: Brand.nightEnd,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          margin,
          12,
          margin,
          keyboard > 0
              ? keyboard + 12
              : bottom == 0
              ? 16
              : bottom + 12,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, child) in children.indexed) ...[
              if (i > 0) const SizedBox(height: 8),
              child,
            ],
          ],
        ),
      ),
    );
  }
}

EdgeInsets pagePadding(BuildContext context, {bool actions = false}) {
  final margin = screenMargin(context);
  return EdgeInsets.fromLTRB(
    margin,
    8,
    margin,
    24 + (actions ? 0 : MediaQuery.paddingOf(context).bottom),
  );
}
