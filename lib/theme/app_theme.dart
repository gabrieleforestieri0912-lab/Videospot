import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_type.dart';

/// App-wide Material theme.
class AppTheme {
  AppTheme._();

  /// Corner radii. Bigger things get rounder corners; small controls stay
  /// tight so the hierarchy reads at a glance.
  static const double radiusSm = 8;
  static const double radiusMd = 14;
  static const double radiusLg = 22;

  static ThemeData get dark {
    const colorScheme = ColorScheme.dark(
      brightness: Brightness.dark,
      primary: AppColors.violet,
      onPrimary: AppColors.paper,
      secondary: AppColors.lilac,
      onSecondary: AppColors.black,
      surface: AppColors.black,
      onSurface: AppColors.paper,
      onSurfaceVariant: AppColors.ash,
      surfaceContainerLowest: AppColors.black,
      surfaceContainerLow: AppColors.graphite,
      surfaceContainer: AppColors.graphite,
      surfaceContainerHigh: AppColors.slate,
      surfaceContainerHighest: AppColors.slate,
      error: AppColors.danger,
      onError: AppColors.black,
      outline: AppColors.line,
      outlineVariant: AppColors.line,
    );

    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      fontFamily: AppType.text,
      scaffoldBackgroundColor: AppColors.black,
      canvasColor: AppColors.black,
      splashFactory: InkSparkle.splashFactory,
      splashColor: AppColors.paper.withValues(alpha: 0.06),
      highlightColor: AppColors.paper.withValues(alpha: 0.04),
      dividerColor: AppColors.line,
    );

    const roundedSheet = RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(radiusLg)),
    );

    return base.copyWith(
      textTheme: base.textTheme.apply(
        fontFamily: AppType.text,
        bodyColor: AppColors.paper,
        displayColor: AppColors.paper,
      ),
      iconTheme: const IconThemeData(color: AppColors.paper, size: 24),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.black,
        surfaceTintColor: Colors.transparent,
        foregroundColor: AppColors.paper,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: AppType.display,
          color: AppColors.paper,
          fontSize: 19,
          fontWeight: FontWeight.w500,
          letterSpacing: -0.2,
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.line,
        thickness: 0.6,
        space: 1,
      ),
      listTileTheme: const ListTileThemeData(
        iconColor: AppColors.ash,
        textColor: AppColors.paper,
        contentPadding: EdgeInsets.symmetric(horizontal: 20),
        minLeadingWidth: 24,
        titleTextStyle: AppType.body,
        subtitleTextStyle: AppType.secondary,
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: AppColors.paper,
        inactiveTrackColor: AppColors.paper.withValues(alpha: 0.18),
        thumbColor: AppColors.paper,
        overlayColor: AppColors.paper.withValues(alpha: 0.08),
        trackHeight: 3,
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
        overlayShape: const RoundSliderOverlayShape(overlayRadius: 18),
      ),
      switchTheme: SwitchThemeData(
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? AppColors.violet
              : AppColors.slate,
        ),
        thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? AppColors.paper
              : AppColors.smoke,
        ),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.paper,
        linearTrackColor: AppColors.line,
        circularTrackColor: Colors.transparent,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.graphite,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusLg),
        ),
        titleTextStyle: AppType.heading.copyWith(fontSize: 20),
        contentTextStyle: AppType.secondary.copyWith(fontSize: 15),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.paper,
          textStyle: AppType.button,
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.graphite,
        modalBackgroundColor: AppColors.graphite,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        dragHandleColor: AppColors.line,
        shape: roundedSheet,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.paper,
        contentTextStyle: AppType.label.copyWith(color: AppColors.black),
        actionTextColor: AppColors.violet,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusMd),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.black,
        selectedColor: AppColors.paper,
        side: const BorderSide(color: AppColors.line),
        labelStyle: AppType.secondary.copyWith(
          color: AppColors.paper,
          fontWeight: FontWeight.w500,
        ),
        secondaryLabelStyle: AppType.secondary.copyWith(
          color: AppColors.black,
          fontWeight: FontWeight.w600,
        ),
        showCheckmark: false,
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        shape: const StadiumBorder(),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.graphite,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        hintStyle: AppType.body.copyWith(color: AppColors.smoke),
        labelStyle: AppType.body.copyWith(color: AppColors.ash),
        floatingLabelStyle: AppType.secondary.copyWith(color: AppColors.ash),
        prefixIconColor: AppColors.ash,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          borderSide: const BorderSide(color: AppColors.line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          borderSide: const BorderSide(color: AppColors.line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          borderSide: const BorderSide(color: AppColors.paper, width: 1.2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          borderSide: const BorderSide(color: AppColors.danger),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          borderSide: const BorderSide(color: AppColors.danger, width: 1.2),
        ),
        errorStyle: AppType.caption.copyWith(color: AppColors.danger),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
        },
      ),
    );
  }
}
