import 'package:flutter/widgets.dart';

abstract final class AppRadius {
  static const xs = 6.0;
  static const s = 10.0;
  static const m = 14.0;
  static const l = 20.0;
  static const xl = 28.0;
}

abstract final class AppShadows {
  static const float = [
    BoxShadow(color: Color(0x7A000000), blurRadius: 24, offset: Offset(0, 8)),
    BoxShadow(color: Color(0x52000000), blurRadius: 6, offset: Offset(0, 2)),
  ];
  static const button = [
    BoxShadow(color: Color(0x40000000), blurRadius: 4, offset: Offset(0, 4)),
  ];
}

const maxContentWidth = 600.0;
const minTouchTarget = 48.0;

bool largeText(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(10) >= 15;

bool lowScreen(BuildContext context) => MediaQuery.sizeOf(context).height < 700;

double screenMargin(BuildContext context) =>
    MediaQuery.sizeOf(context).width < 360 ? 16 : 20;

double skyMargin(BuildContext context) =>
    MediaQuery.sizeOf(context).width < 375 ? 20 : 28;
