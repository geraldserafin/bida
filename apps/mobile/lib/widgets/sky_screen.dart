import 'dart:math';

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'backdrop.dart';

class SkyScreen extends StatelessWidget {
  const SkyScreen({
    super.key,
    required this.top,
    this.back,
    this.buttons = const [],
    this.buttonFrom = 0,
    this.footer,
    this.drifting = false,
  });

  final List<Widget> top;
  final Widget? back;
  final List<Widget> buttons;
  final double buttonFrom;
  final Widget? footer;
  final bool drifting;

  @override
  Widget build(BuildContext context) {
    final margin = skyMargin(context);
    final padding = MediaQuery.paddingOf(context);
    final large = largeText(context);
    return Scaffold(
      backgroundColor: Brand.night,
      resizeToAvoidBottomInset: false,
      body: SkyBackground(
        drifting: drifting,
        child: LayoutBuilder(
          builder: (context, box) {
            final keyboard = MediaQuery.viewInsetsOf(context).bottom;
            final content = Padding(
              padding: EdgeInsets.only(top: padding.top),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (back != null)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Padding(
                        padding: EdgeInsets.only(left: max(0, margin - 19)),
                        child: back,
                      ),
                    ),
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      margin,
                      back == null ? 24 : 8,
                      margin,
                      0,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: top,
                    ),
                  ),
                ],
              ),
            );
            return SingleChildScrollView(
              padding: EdgeInsets.only(bottom: keyboard),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: box.maxHeight),
                child: IntrinsicHeight(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: keyboard > 0
                              ? 0
                              : box.maxHeight * buttonFrom,
                        ),
                        child: large
                            ? ColoredBox(
                                color: Brand.night.withValues(alpha: 0.64),
                                child: content,
                              )
                            : content,
                      ),
                      Padding(
                        padding: EdgeInsets.fromLTRB(margin, 0, margin, 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: buttons,
                        ),
                      ),
                      const Spacer(),
                      if (footer != null)
                        Padding(
                          padding: EdgeInsets.fromLTRB(
                            margin,
                            0,
                            margin,
                            padding.bottom + 20,
                          ),
                          child: footer,
                        ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
