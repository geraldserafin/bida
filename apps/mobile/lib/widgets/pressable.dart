import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required this.child,
    required this.onTap,
    this.onLongPress,
    this.color = Colors.transparent,
    this.contentColor,
    this.shape = const StadiumBorder(),
    this.scale = 0.97,
    this.pressedOpacity = 0.10,
    this.shadows,
    this.onSky = false,
    this.onPressedChanged,
    this.semanticLabel,
    this.semanticHint,
    this.selected,
    this.button = true,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final Color color;
  final Color? contentColor;
  final OutlinedBorder shape;
  final double scale;
  final double pressedOpacity;
  final List<BoxShadow>? shadows;
  final bool onSky;
  final ValueChanged<bool>? onPressedChanged;
  final String? semanticLabel;
  final String? semanticHint;
  final bool? selected;
  final bool button;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _pressed = false;
  bool _focused = false;

  void _press(bool value) {
    if (_pressed == value || !mounted) return;
    setState(() => _pressed = value);
    widget.onPressedChanged?.call(value);
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final content = widget.contentColor ?? c.text;
    final ring =
        _focused &&
        FocusManager.instance.highlightMode == FocusHighlightMode.traditional;
    Widget result = Material(
      color: widget.color,
      shape: widget.shape,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: widget.onTap,
        onLongPress: widget.onLongPress,
        onHighlightChanged: _press,
        onFocusChange: (v) => setState(() => _focused = v),
        customBorder: widget.shape,
        focusColor: Colors.transparent,
        highlightColor: content.withValues(alpha: widget.pressedOpacity),
        child: widget.child,
      ),
    );
    result = CustomPaint(
      foregroundPainter: ring
          ? _FocusRing(
              shape: widget.shape,
              color: widget.onSky ? SkyColors.text : c.primary,
              outer: widget.onSky ? Brand.violet : null,
              direction: Directionality.of(context),
            )
          : null,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          shape: widget.shape.copyWith(side: BorderSide.none),
          shadows: _pressed ? null : widget.shadows,
        ),
        child: result,
      ),
    );
    result = AnimatedScale(
      scale: _pressed && !AppMotion.reduced(context) ? widget.scale : 1,
      duration: AppMotion.d100,
      curve: AppMotion.standard,
      child: result,
    );
    return Semantics(
      container: true,
      button: widget.button && widget.onTap != null,
      enabled: widget.onTap != null,
      selected: widget.selected,
      label: widget.semanticLabel,
      hint: widget.semanticHint,
      excludeSemantics: widget.semanticLabel != null,
      onTap: widget.semanticLabel == null ? null : widget.onTap,
      onLongPress: widget.semanticLabel == null ? null : widget.onLongPress,
      child: result,
    );
  }
}

class _FocusRing extends CustomPainter {
  _FocusRing({
    required this.shape,
    required this.color,
    required this.outer,
    required this.direction,
  });

  final OutlinedBorder shape;
  final Color color;
  final Color? outer;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    void ring(double distance, Color color) => shape
        .copyWith(side: BorderSide(color: color, width: 2))
        .paint(
          canvas,
          (Offset.zero & size).inflate(distance),
          textDirection: direction,
        );
    ring(4, color);
    if (outer case final outer?) ring(6, outer);
  }

  @override
  bool shouldRepaint(_FocusRing old) =>
      old.color != color || old.outer != outer || old.shape != shape;
}

class TouchTarget extends StatelessWidget {
  const TouchTarget({super.key, required this.child, required this.onTap});

  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    excludeFromSemantics: true,
    onTap: onTap,
    child: ConstrainedBox(
      constraints: const BoxConstraints(
        minHeight: minTouchTarget,
        minWidth: minTouchTarget,
      ),
      child: Center(widthFactor: 1, heightFactor: 1, child: child),
    ),
  );
}
