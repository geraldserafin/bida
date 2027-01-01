import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../theme/app_theme.dart';

class LoadingRows extends StatefulWidget {
  const LoadingRows({
    super.key,
    this.rows = 6,
    this.hero = false,
    this.margin = true,
  });

  final int rows;
  final bool hero;
  final bool margin;

  @override
  State<LoadingRows> createState() => _LoadingRowsState();
}

class _LoadingRowsState extends State<LoadingRows>
    with TickerProviderStateMixin {
  late final _delay = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 450),
  )..forward();
  late final _shine = AnimationController(
    vsync: this,
    duration: AppMotion.d1200,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    AppMotion.reduced(context) ? _shine.stop() : _shine.repeat();
  }

  @override
  void dispose() {
    _delay.dispose();
    _shine.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    Widget block(double? width, double height, {double radius = 6}) =>
        Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            color: c.surface2,
            borderRadius: BorderRadius.circular(radius),
          ),
        );
    return Semantics(
      label: AppLocalizations.of(context).loading,
      liveRegion: true,
      excludeSemantics: true,
      child: FadeTransition(
        opacity: CurvedAnimation(
          parent: _delay,
          curve: const Interval(0.66, 1),
        ),
        child: AnimatedBuilder(
          animation: _shine,
          builder: (context, child) => ShaderMask(
            blendMode: BlendMode.srcATop,
            shaderCallback: (rect) {
              final x = _shine.value * 2.4 - 0.7;
              return LinearGradient(
                begin: Alignment(x * 2 - 1.4, 0),
                end: Alignment(x * 2 - 0.6, 0),
                colors: const [
                  Color(0x00FFFFFF),
                  Color(0x14FFFFFF),
                  Color(0x00FFFFFF),
                ],
              ).createShader(rect);
            },
            child: child,
          ),
          child: SingleChildScrollView(
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.symmetric(
              horizontal: widget.margin ? screenMargin(context) : 0,
              vertical: 16,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (widget.hero) ...[
                  block(160, 14),
                  const SizedBox(height: 12),
                  block(200, 36, radius: 10),
                  const SizedBox(height: 32),
                ],
                for (var i = 0; i < widget.rows; i++)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Row(
                      children: [
                        block(40, 40, radius: 20),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              block(96 + (i * 37) % 72, 14),
                              const SizedBox(height: 8),
                              block(64 + (i * 53) % 64, 10),
                            ],
                          ),
                        ),
                        block(72, 14),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
