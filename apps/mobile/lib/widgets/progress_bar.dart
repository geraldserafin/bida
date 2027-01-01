import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

enum BudgetLevel { normal, near, over }

BudgetLevel budgetLevel(int spentMinor, int planMinor) {
  if (spentMinor > planMinor) return BudgetLevel.over;
  if (planMinor > 0 && spentMinor * 100 >= planMinor * 80) {
    return BudgetLevel.near;
  }
  return BudgetLevel.normal;
}

class BudgetBar extends StatelessWidget {
  const BudgetBar({
    super.key,
    required this.fraction,
    required this.level,
    this.pace,
    this.thickness = 6,
    this.backdrop,
    this.semanticValue,
  });

  final double fraction;
  final BudgetLevel level;
  final double? pace;
  final double thickness;
  final Color? backdrop;
  final String? semanticValue;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final fill = switch (level) {
      BudgetLevel.normal => c.data,
      BudgetLevel.near => c.warning,
      BudgetLevel.over => c.danger,
    };
    final value = level == BudgetLevel.over ? 1.0 : fraction.clamp(0.0, 1.0);
    return Semantics(
      value: semanticValue,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: value),
        duration: AppMotion.of(context, AppMotion.d500),
        curve: AppMotion.enter,
        builder: (context, shown, _) => CustomPaint(
          size: Size(double.infinity, thickness + 6),
          painter: _BarPainter(
            value: shown,
            track: c.track,
            fill: fill,
            pace: level == BudgetLevel.over ? null : pace,
            marker: c.text,
            backdrop: backdrop ?? c.surface,
            thickness: thickness,
          ),
        ),
      ),
    );
  }
}

class _BarPainter extends CustomPainter {
  _BarPainter({
    required this.value,
    required this.track,
    required this.fill,
    required this.pace,
    required this.marker,
    required this.backdrop,
    required this.thickness,
  });

  final double value;
  final Color track;
  final Color fill;
  final double? pace;
  final Color marker;
  final Color backdrop;
  final double thickness;

  @override
  void paint(Canvas canvas, Size size) {
    final radius = Radius.circular(thickness / 2);
    final top = (size.height - thickness) / 2;
    RRect bar(double width) => RRect.fromRectAndRadius(
      Rect.fromLTWH(0, top, width, thickness),
      radius,
    );
    canvas.drawRRect(bar(size.width), Paint()..color = track);
    if (value > 0) {
      canvas.drawRRect(
        bar((size.width * value).clamp(thickness, size.width)),
        Paint()..color = fill,
      );
    }
    if (pace case final pace?) {
      final x = (size.width * pace).clamp(3.0, size.width - 3);
      final height = thickness + 6;
      Rect tick(double grow) => Rect.fromCenter(
        center: Offset(x, size.height / 2),
        width: 2 + grow * 2,
        height: height,
      );
      canvas.drawRect(tick(2), Paint()..color = backdrop);
      canvas.drawRRect(
        RRect.fromRectAndRadius(tick(0), const Radius.circular(1)),
        Paint()..color = marker,
      );
    }
  }

  @override
  bool shouldRepaint(_BarPainter old) =>
      old.value != value ||
      old.fill != fill ||
      old.pace != pace ||
      old.backdrop != backdrop;
}
