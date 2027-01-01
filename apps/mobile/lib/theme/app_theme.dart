import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_dimens.dart';
import 'app_type.dart';

export 'app_colors.dart';
export 'app_dimens.dart';
export 'app_icons.dart';
export 'app_motion.dart';
export 'app_type.dart';

abstract final class AppTheme {
  static final ThemeData night = _build(AppColors.night);

  static ThemeData _build(AppColors c) {
    final scheme = const ColorScheme.dark().copyWith(
      primary: c.primary,
      onPrimary: c.onPrimary,
      primaryContainer: c.primaryContainer,
      onPrimaryContainer: c.onPrimaryContainer,
      secondary: c.data,
      onSecondary: c.background,
      secondaryContainer: c.primaryContainer,
      onSecondaryContainer: c.onPrimaryContainer,
      tertiary: c.positive,
      surface: c.background,
      onSurface: c.text,
      onSurfaceVariant: c.textSecondary,
      surfaceContainerLowest: c.background,
      surfaceContainerLow: c.surface,
      surfaceContainer: c.surface2,
      surfaceContainerHigh: c.surface3,
      surfaceContainerHighest: c.surface3,
      outline: c.borderStrong,
      outlineVariant: c.borderDefault,
      error: c.danger,
      onError: c.background,
      errorContainer: c.dangerContainer,
      onErrorContainer: c.onDangerContainer,
      inverseSurface: c.inverseSurface,
      onInverseSurface: c.onInverseSurface,
      inversePrimary: c.inversePrimary,
      scrim: c.scrim,
    );
    final text = TextTheme(
      displayLarge: AppType.amountDisplay,
      displayMedium: AppType.amountHero,
      displaySmall: AppType.amountHero,
      headlineLarge: AppType.title1,
      headlineMedium: AppType.title1,
      headlineSmall: AppType.title2,
      titleLarge: AppType.title2,
      titleMedium: AppType.title3,
      titleSmall: AppType.body1Strong,
      bodyLarge: AppType.body1,
      bodyMedium: AppType.body2,
      bodySmall: AppType.caption.copyWith(color: c.textSecondary),
      labelLarge: AppType.label1,
      labelMedium: AppType.label2,
      labelSmall: AppType.label3,
    );
    final themed = text
        .apply(bodyColor: c.text, displayColor: c.text)
        .copyWith(bodySmall: text.bodySmall);

    OutlineInputBorder field(Color color, double width) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.m),
      borderSide: BorderSide(color: color, width: width),
    );

    final base = ThemeData(
      brightness: Brightness.dark,
      colorScheme: scheme,
      fontFamily: AppType.family,
      fontFamilyFallback: AppType.fallback,
      useMaterial3: true,
    );

    return base.copyWith(
      textTheme: themed,
      scaffoldBackgroundColor: c.background,
      extensions: [c],
      splashFactory: NoSplash.splashFactory,
      splashColor: Colors.transparent,
      highlightColor: c.text.withValues(alpha: 0.10),
      hoverColor: c.text.withValues(alpha: 0.05),
      focusColor: c.text.withValues(alpha: 0.08),
      materialTapTargetSize: MaterialTapTargetSize.padded,
      iconTheme: IconThemeData(
        color: c.text,
        size: 24,
        weight: 400,
        grade: -25,
        opticalSize: 24,
        fill: 0,
      ),
      dividerTheme: DividerThemeData(
        color: c.borderDefault,
        thickness: 1,
        space: 1,
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: c.text,
          disabledForegroundColor: c.textDisabled,
          minimumSize: const Size.square(minTouchTarget),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: c.primary,
          disabledForegroundColor: c.textDisabled,
          minimumSize: const Size(64, 36),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          shape: const StadiumBorder(),
          textStyle: AppType.label2,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: c.primary,
          foregroundColor: c.onPrimary,
          disabledBackgroundColor: c.surface3,
          disabledForegroundColor: c.textDisabled,
          minimumSize: const Size(96, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          shape: const StadiumBorder(),
          textStyle: AppType.label1,
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: c.surface3,
        surfaceTintColor: Colors.transparent,
        barrierColor: c.scrim,
        titleTextStyle: AppType.title2.copyWith(color: c.text),
        contentTextStyle: AppType.body2.copyWith(color: c.textSecondary),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: c.surface2,
        modalBackgroundColor: c.surface2,
        modalBarrierColor: c.scrim,
        surfaceTintColor: Colors.transparent,
        constraints: const BoxConstraints(maxWidth: maxContentWidth),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadius.xl),
          ),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: c.surface3,
        surfaceTintColor: Colors.transparent,
        textStyle: AppType.body1.copyWith(color: c.text),
        menuPadding: const EdgeInsets.symmetric(vertical: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.l),
        ),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: c.surface4,
          borderRadius: BorderRadius.circular(AppRadius.s),
          boxShadow: AppShadows.float,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        textStyle: AppType.body2.copyWith(color: c.text),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: c.primary),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: c.primary,
        selectionColor: c.primary.withValues(alpha: 0.32),
        selectionHandleColor: c.primary,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.surface2,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        hintStyle: AppType.body1.copyWith(color: c.textTertiary),
        labelStyle: AppType.body1.copyWith(color: c.textSecondary),
        helperStyle: AppType.caption.copyWith(color: c.textSecondary),
        errorStyle: AppType.caption.copyWith(color: c.danger),
        suffixStyle: AppType.body1.copyWith(color: c.textSecondary),
        helperMaxLines: 2,
        errorMaxLines: 3,
        border: field(c.borderStrong, 1),
        enabledBorder: field(c.borderStrong, 1),
        disabledBorder: field(c.borderDefault, 1),
        focusedBorder: field(c.primary, 2),
        errorBorder: field(c.danger, 2),
        focusedErrorBorder: field(c.danger, 2),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: c.inverseSurface,
        contentTextStyle: AppType.body2.copyWith(color: c.onInverseSurface),
        actionTextColor: c.inversePrimary,
        behavior: SnackBarBehavior.floating,
        elevation: 6,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.m),
        ),
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: c.surface2,
        surfaceTintColor: Colors.transparent,
        headerBackgroundColor: c.surface2,
        headerForegroundColor: c.text,
        weekdayStyle: AppType.caption.copyWith(color: c.textTertiary),
        dayStyle: AppType.body1,
        yearStyle: AppType.label2,
        todayBorder: BorderSide(color: c.primary),
        todayForegroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? c.onPrimary : c.text,
        ),
        rangeSelectionBackgroundColor: c.primaryContainer,
        rangePickerBackgroundColor: c.surface2,
        rangePickerHeaderBackgroundColor: c.surface2,
        rangePickerHeaderForegroundColor: c.text,
      ),
      timePickerTheme: TimePickerThemeData(
        backgroundColor: c.surface3,
        dialBackgroundColor: c.surface2,
        hourMinuteColor: c.surface2,
        hourMinuteTextStyle: AppType.amountHero,
        helpTextStyle: AppType.body2.copyWith(color: c.textSecondary),
      ),
    );
  }
}
