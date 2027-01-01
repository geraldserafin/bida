import 'package:flutter/widgets.dart';

abstract final class AppMotion {
  static const d50 = Duration(milliseconds: 50);
  static const d100 = Duration(milliseconds: 100);
  static const d150 = Duration(milliseconds: 150);
  static const d200 = Duration(milliseconds: 200);
  static const d250 = Duration(milliseconds: 250);
  static const d300 = Duration(milliseconds: 300);
  static const d400 = Duration(milliseconds: 400);
  static const d500 = Duration(milliseconds: 500);
  static const d1200 = Duration(milliseconds: 1200);
  static const d7000 = Duration(milliseconds: 7000);

  static const standard = Cubic(0.2, 0, 0, 1);
  static const enter = Cubic(0.05, 0.7, 0.1, 1);
  static const exit = Cubic(0.3, 0, 0.8, 0.15);
  static const drift = Cubic(0.42, 0, 0.58, 1);

  static bool reduced(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context);

  static Duration of(BuildContext context, Duration duration) =>
      reduced(context) ? Duration.zero : duration;
}
