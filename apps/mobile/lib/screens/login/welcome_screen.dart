import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../theme/app_theme.dart';
import '../../widgets/backdrop.dart';
import '../../widgets/sky_widgets.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key, required this.onStart});

  final VoidCallback onStart;

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen>
    with SingleTickerProviderStateMixin {
  static bool _played = false;

  late final _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3700),
    value: _played ? 1 : 0,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (AppMotion.reduced(context)) {
      _intro.value = 1;
    } else if (!_played) {
      _intro.forward();
    }
    _played = true;
  }

  @override
  void dispose() {
    _intro.dispose();
    super.dispose();
  }

  double _part(double from, double to, Curve curve) =>
      Interval(from, to, curve: curve).transform(_intro.value);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: Brand.night,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: () => _intro.value = 1,
        child: AnimatedBuilder(
          animation: _intro,
          builder: (context, _) {
            final grown = _part(0, 0.13, Curves.easeOutBack);
            final settled = _part(0.13, 0.30, Curves.easeOutCubic);
            final opened = _part(0.48, 0.68, Curves.easeOutCubic);
            final risen = _part(0.78, 1, AppMotion.enter);
            return Stack(
              fit: StackFit.expand,
              children: [
                Opacity(
                  opacity: opened,
                  child: const SkyBackground(
                    drifting: true,
                    child: SizedBox.expand(),
                  ),
                ),
                LayoutBuilder(
                  builder: (context, box) => SingleChildScrollView(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minHeight: box.maxHeight),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: skyMargin(context),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            SizedBox(
                              height: box.maxHeight * 0.325 + 37 * (1 - risen),
                            ),
                            Center(
                              child: _Greeting(
                                scale: 1 + 30 / 94 * (grown - settled),
                                line: settled,
                                opened: opened,
                              ),
                            ),
                            SizedBox(height: box.maxHeight * 0.105),
                            Opacity(
                              opacity: risen,
                              child: IgnorePointer(
                                ignoring: risen < 1,
                                child: Column(
                                  children: [
                                    SkyButton(
                                      label: l10n.signInAction,
                                      glass: true,
                                      onPressed: widget.onStart,
                                    ),
                                    const SizedBox(height: 24),
                                    SkyButton(
                                      label: l10n.signUp,
                                      onPressed: widget.onStart,
                                    ),
                                    const SizedBox(height: 24),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Greeting extends StatelessWidget {
  const _Greeting({
    required this.scale,
    required this.line,
    required this.opened,
  });

  final double scale;
  final double line;
  final double opened;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      header: true,
      label: '${l10n.welcome} ${l10n.welcomeName}',
      excludeSemantics: true,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Transform.scale(scale: scale, child: const AppLogo()),
            Opacity(
              opacity: line,
              child: const SizedBox(
                width: 2,
                height: 94,
                child: ColoredBox(color: Brand.coral),
              ),
            ),
            ClipRect(
              child: Align(
                alignment: Alignment.centerLeft,
                widthFactor: opened,
                child: Padding(
                  padding: const EdgeInsets.only(left: 10),
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: '${l10n.welcome}\n',
                          style: AppType.title1Light.copyWith(
                            color: SkyColors.text,
                          ),
                        ),
                        TextSpan(
                          text: l10n.welcomeName,
                          style: AppType.title1.copyWith(color: Brand.coral),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
