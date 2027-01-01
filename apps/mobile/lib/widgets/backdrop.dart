import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../theme/app_theme.dart';

class NightBackground extends StatelessWidget {
  const NightBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Brand.night, Brand.night, Brand.nightEnd],
        stops: [0, 0.4, 1],
      ),
    ),
    child: Stack(
      fit: StackFit.expand,
      children: [
        const Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: 240,
          child: _Stars(opacity: 0.30, solidUntil: 0.5, goneAt: 1),
        ),
        child,
      ],
    ),
  );
}

class SkyBackground extends StatelessWidget {
  const SkyBackground({super.key, required this.child, this.drifting = false});

  final Widget child;
  final bool drifting;

  static const gradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Brand.night,
      Brand.night,
      Brand.violet,
      Brand.purple,
      Brand.pink,
      Brand.coral,
    ],
    stops: [0, 0.273, 0.438, 0.626, 0.829, 1],
  );

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(gradient: gradient),
    child: Stack(
      fit: StackFit.expand,
      children: [
        if (!MediaQuery.highContrastOf(context))
          _Stars(
            opacity: 0.60,
            solidUntil: 0.45,
            goneAt: 0.62,
            drifting: drifting && !AppMotion.reduced(context),
          ),
        child,
      ],
    ),
  );
}

class _Stars extends StatefulWidget {
  const _Stars({
    required this.opacity,
    required this.solidUntil,
    required this.goneAt,
    this.drifting = false,
  });

  final double opacity;
  final double solidUntil;
  final double goneAt;
  final bool drifting;

  @override
  State<_Stars> createState() => _StarsState();
}

class _StarsState extends State<_Stars> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: AppMotion.d7000,
  );

  @override
  void initState() {
    super.initState();
    if (widget.drifting) _controller.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(_Stars old) {
    super.didUpdateWidget(old);
    if (widget.drifting == old.drifting) return;
    widget.drifting ? _controller.repeat(reverse: true) : _controller.stop();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: IgnorePointer(
      child: Opacity(
        opacity: widget.opacity,
        child: ShaderMask(
          blendMode: BlendMode.dstIn,
          shaderCallback: (rect) => LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: const [Colors.white, Colors.white, Color(0x00FFFFFF)],
            stops: [0, widget.solidUntil, widget.goneAt],
          ).createShader(rect),
          child: ClipRect(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, image) => Transform.translate(
                offset: Offset(
                  40 * (AppMotion.drift.transform(_controller.value) - 1),
                  0,
                ),
                child: image,
              ),
              child: const OverflowBox(
                alignment: Alignment.topLeft,
                maxWidth: double.infinity,
                maxHeight: double.infinity,
                child: Image(
                  image: AssetImage('assets/brand/stars.webp'),
                  width: 720,
                  height: 720,
                  fit: BoxFit.fill,
                  excludeFromSemantics: true,
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 94, this.semanticLabel});

  final double size;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => SvgPicture.asset(
    'assets/brand/logo.svg',
    width: size,
    height: size,
    semanticsLabel: semanticLabel,
    excludeFromSemantics: semanticLabel == null,
  );
}

class LogoWithName extends StatelessWidget {
  const LogoWithName({super.key});

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Bida',
    excludeSemantics: true,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const AppLogo(size: 40),
        const SizedBox(width: 12),
        const SizedBox(
          width: 2,
          height: 40,
          child: ColoredBox(color: Brand.coral),
        ),
        const SizedBox(width: 12),
        Text(
          'BIDA',
          style: AppType.label1.copyWith(
            color: SkyColors.text,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );
}
