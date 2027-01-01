import 'dart:ui';

import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../theme/app_theme.dart';
import 'app_scaffold.dart';

class TabPage extends StatefulWidget {
  const TabPage({
    super.key,
    required this.title,
    required this.children,
    this.onTitle,
    this.actions = const [],
    this.onRefresh,
  });

  final String title;
  final VoidCallback? onTitle;
  final List<Widget> actions;
  final List<Widget> children;
  final Future<void> Function()? onRefresh;

  @override
  State<TabPage> createState() => _TabPageState();
}

class _TabPageState extends State<TabPage> {
  bool _scrolled = false;

  bool _onScroll(ScrollNotification n) {
    if (n.metrics.axis != Axis.vertical) return false;
    final scrolled = n.metrics.pixels > 40;
    if (scrolled != _scrolled) setState(() => _scrolled = scrolled);
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final padding = MediaQuery.paddingOf(context);
    final margin = screenMargin(context);
    final duration = AppMotion.of(context, AppMotion.d150);

    Widget list = ListView(
      primary: true,
      padding: EdgeInsets.fromLTRB(
        margin,
        padding.top + 56,
        margin,
        padding.bottom + 24,
      ),
      children: [
        _LargeTitle(title: widget.title, onTap: widget.onTitle),
        const SizedBox(height: 8),
        ...widget.children,
      ],
    );
    if (widget.onRefresh != null) {
      list = RefreshIndicator(
        onRefresh: widget.onRefresh!,
        edgeOffset: padding.top + 56,
        color: c.primary,
        backgroundColor: c.surface3,
        child: list,
      );
    }

    return AppScaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: NotificationListener<ScrollNotification>(
              onNotification: _onScroll,
              child: list,
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: _BarMaterial(
              visible: _scrolled,
              child: Padding(
                padding: EdgeInsets.only(top: padding.top),
                child: SizedBox(
                  height: 56,
                  child: Row(
                    children: [
                      const SizedBox(width: 20),
                      Expanded(
                        child: ExcludeSemantics(
                          child: AnimatedOpacity(
                            opacity: _scrolled ? 1 : 0,
                            duration: duration,
                            child: Text(
                              widget.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppType.title3.copyWith(color: c.text),
                            ),
                          ),
                        ),
                      ),
                      ...widget.actions,
                      const SizedBox(width: 8),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LargeTitle extends StatelessWidget {
  const _LargeTitle({required this.title, required this.onTap});

  final String title;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final text = Text(
      title,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: AppType.title1.copyWith(color: c.text),
    );
    return Semantics(
      header: true,
      button: onTap != null,
      hint: onTap == null ? null : AppLocalizations.of(context).chooseHousehold,
      child: onTap == null
          ? text
          : InkWell(
              borderRadius: BorderRadius.circular(AppRadius.m),
              onTap: onTap,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: minTouchTarget),
                child: Row(
                  children: [
                    Flexible(child: text),
                    const SizedBox(width: 4),
                    const Icon(AppIcons.expandMore),
                  ],
                ),
              ),
            ),
    );
  }
}

class _BarMaterial extends StatelessWidget {
  const _BarMaterial({required this.visible, required this.child});

  final bool visible;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final content = AnimatedContainer(
      duration: AppMotion.of(context, AppMotion.d150),
      decoration: BoxDecoration(
        color: visible ? c.bar : c.bar.withValues(alpha: 0),
        border: Border(
          bottom: BorderSide(
            color: visible ? c.border : c.border.withValues(alpha: 0),
          ),
        ),
      ),
      child: child,
    );
    if (!visible) return content;
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: content,
      ),
    );
  }
}

/// The top bar of a form opened over a tab: a close cross, the title, and
/// where the entry goes ("Dom · Listopad").
class FormTopBar extends StatelessWidget implements PreferredSizeWidget {
  const FormTopBar({
    super.key,
    required this.title,
    this.where,
    this.actions = const [],
    this.modal = false,
  });

  final String title;

  /// Where the entry goes, shown muted on the right.
  final String? where;
  final List<Widget> actions;
  final bool modal;

  @override
  Size get preferredSize => const Size.fromHeight(56);

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final l10n = MaterialLocalizations.of(context);
    return SafeArea(
      bottom: false,
      child: SizedBox(
        height: 56,
        child: Row(
          children: [
            const SizedBox(width: 4),
            IconButton(
              tooltip: modal ? l10n.closeButtonTooltip : l10n.backButtonTooltip,
              icon: Icon(modal ? AppIcons.close : AppIcons.chevronLeft),
              onPressed: () => Navigator.of(context).maybePop(),
            ),
            const SizedBox(width: 4),
            Expanded(
              flex: 3,
              child: Semantics(
                header: true,
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppType.title3.copyWith(color: c.text),
                ),
              ),
            ),
            if (where != null)
              Expanded(
                flex: 2,
                child: Padding(
                  padding: const EdgeInsets.only(left: 12, right: 12),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: Text(
                      where!,
                      style: AppType.caption.copyWith(color: c.textSecondary),
                    ),
                  ),
                ),
              ),
            ...actions,
            const SizedBox(width: 8),
          ],
        ),
      ),
    );
  }
}
