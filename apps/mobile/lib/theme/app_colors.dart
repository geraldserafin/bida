import 'package:flutter/material.dart';

abstract final class Brand {
  static const night = Color(0xFF050608);
  static const nightEnd = Color(0xFF110D24);
  static const violet = Color(0xFF2E205E);
  static const purple = Color(0xFF803689);
  static const pink = Color(0xFFE26B99);
  static const coral = Color(0xFFFA9479);
}

abstract final class SkyColors {
  static const text = Color(0xFFFFFFFF);
  static const textSecondary = Color(0xCCFFFFFF);
  static const placeholder = Color(0xB3FFFFFF);
  static const textDark = Brand.violet;
  static const glassFill = Color(0x14D9D9D9);
  static const glassFocus = Color(0x24FFFFFF);
  static const glassBorder = Color(0x73FFFFFF);
  static const error = Color(0xFFFED1D3);
}

abstract final class CategoryColors {
  static const salmon = Color(0xFFFFA08F);
  static const orange = Color(0xFFF6AB6B);
  static const gold = Color(0xFFDCBA5C);
  static const lime = Color(0xFFB4C96D);
  static const green = Color(0xFF83D494);
  static const sea = Color(0xFF52D7C1);
  static const cyan = Color(0xFF47D2E8);
  static const blue = Color(0xFF6FC8FF);
  static const cornflower = Color(0xFFA0BAFF);
  static const violet = Color(0xFFCAACFF);
  static const orchid = Color(0xFFE9A1E3);
  static const rose = Color(0xFFFD9CBA);
  static const neutral = Color(0xFFA29DB9);
}

class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.background,
    required this.surface,
    required this.surface2,
    required this.surface3,
    required this.surface4,
    required this.text,
    required this.textSecondary,
    required this.textTertiary,
    required this.textDisabled,
    required this.primary,
    required this.onPrimary,
    required this.primaryContainer,
    required this.onPrimaryContainer,
    required this.data,
    required this.positive,
    required this.positiveContainer,
    required this.onPositiveContainer,
    required this.warning,
    required this.warningContainer,
    required this.onWarningContainer,
    required this.danger,
    required this.dangerContainer,
    required this.onDangerContainer,
    required this.info,
    required this.infoContainer,
    required this.onInfoContainer,
    required this.border,
    required this.borderDefault,
    required this.borderStrong,
    required this.track,
    required this.scrim,
    required this.bar,
    required this.inverseSurface,
    required this.onInverseSurface,
    required this.inversePrimary,
  });

  final Color background;
  final Color surface;
  final Color surface2;
  final Color surface3;
  final Color surface4;
  final Color text;
  final Color textSecondary;
  final Color textTertiary;
  final Color textDisabled;
  final Color primary;
  final Color onPrimary;
  final Color primaryContainer;
  final Color onPrimaryContainer;
  final Color data;
  final Color positive;
  final Color positiveContainer;
  final Color onPositiveContainer;
  final Color warning;
  final Color warningContainer;
  final Color onWarningContainer;
  final Color danger;
  final Color dangerContainer;
  final Color onDangerContainer;
  final Color info;
  final Color infoContainer;
  final Color onInfoContainer;
  final Color border;
  final Color borderDefault;
  final Color borderStrong;
  final Color track;
  final Color scrim;
  final Color bar;
  final Color inverseSurface;
  final Color onInverseSurface;
  final Color inversePrimary;

  Color get textMuted => textSecondary;

  static const night = AppColors(
    background: Brand.night,
    surface: Color(0xFF19152D),
    surface2: Color(0xFF221E3B),
    surface3: Color(0xFF2C264B),
    surface4: Color(0xFF37305C),
    text: Color(0xFFFFFFFF),
    textSecondary: Color(0xFFC8C4D9),
    textTertiary: Color(0xFFA29DB9),
    textDisabled: Color(0xFF635F7B),
    primary: Brand.coral,
    onPrimary: Brand.violet,
    primaryContainer: Color(0xFF433182),
    onPrimaryContainer: Color(0xFFFFD2C5),
    data: Color(0xFFAE9BF2),
    positive: Color(0xFF5ED39B),
    positiveContainer: Color(0xFF0F3326),
    onPositiveContainer: Color(0xFFA8F0CA),
    warning: Color(0xFFF5C04F),
    warningContainer: Color(0xFF3A2D0C),
    onWarningContainer: Color(0xFFFFE2A3),
    danger: Color(0xFFFF576A),
    dangerContainer: Color(0xFF44131A),
    onDangerContainer: Color(0xFFFED1D3),
    info: Color(0xFF72B7FF),
    infoContainer: Color(0xFF0F2A45),
    onInfoContainer: Color(0xFFCDE5FF),
    border: Color(0x14FFFFFF),
    borderDefault: Color(0x24FFFFFF),
    borderStrong: Color(0xFF7A7599),
    track: Color(0x24FFFFFF),
    scrim: Color(0xA3050608),
    bar: Color(0xE019152D),
    inverseSurface: Color(0xFFEDEBF8),
    onInverseSurface: Color(0xFF1A1434),
    inversePrimary: Brand.purple,
  );

  static AppColors of(BuildContext context) =>
      Theme.of(context).extension<AppColors>() ?? night;

  @override
  AppColors copyWith() => this;

  @override
  AppColors lerp(AppColors? other, double t) =>
      t < 0.5 || other == null ? this : other;
}
