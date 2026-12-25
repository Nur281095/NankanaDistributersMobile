import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_palette.dart';
import 'app_radius.dart';
import 'app_spacing.dart';
import 'app_typography.dart';

/// Builds the single [ThemeData] used by the app. Screens should style
/// widgets by reading from `Theme.of(context)` / the `AppColors`,
/// `AppTypography`, `AppSpacing`, `AppRadius` tokens rather than
/// hardcoding values, so the whole app stays in sync with Figma.
abstract final class AppTheme {
  static ThemeData get light {
    final base = ThemeData(
      useMaterial3: true,
      extensions: const [AppPalette.light],
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.brandPrimary,
        primary: AppColors.brandPrimary,
        onPrimary: Colors.white,
        secondary: AppColors.accentOrange,
        onSecondary: AppColors.textOnAccent,
        error: AppColors.danger,
        surface: AppColors.surface,
        onSurface: AppColors.textPrimary,
      ),
      scaffoldBackgroundColor: AppColors.pageBackground,
      fontFamily: AppTypography.bodyRegular().fontFamily,
    );

    return base.copyWith(
      textTheme: AppTypography.textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.surfaceTint,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: AppTypography.h1(),
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        toolbarHeight: AppSpacing.topBarHeight,
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.smRadius,
          side: const BorderSide(color: AppColors.borderCard),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.borderLight,
        thickness: 1,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md + 1,
          vertical: AppSpacing.md + 2,
        ),
        hintStyle: AppTypography.input(color: AppColors.textTertiary),
        border: OutlineInputBorder(
          borderRadius: AppRadius.smRadius,
          borderSide: const BorderSide(color: AppColors.borderDefault),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadius.smRadius,
          borderSide: const BorderSide(color: AppColors.borderDefault),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadius.smRadius,
          borderSide: const BorderSide(
            color: AppColors.brandPrimary,
            width: 1.5,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: AppRadius.smRadius,
          borderSide: const BorderSide(color: AppColors.danger),
        ),
      ),
    );
  }

  static ThemeData get dark {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.brandPrimary,
      brightness: Brightness.dark,
      surface: AppPalette.dark.surface,
      onSurface: AppPalette.dark.textPrimary,
    );
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppPalette.dark.pageBackgroundCool,
      fontFamily: AppTypography.fontFamily,
      extensions: const [AppPalette.dark],
      appBarTheme: AppBarTheme(
        backgroundColor: AppPalette.dark.pageBackgroundCool,
        foregroundColor: AppPalette.dark.textPrimary,
        surfaceTintColor: Colors.transparent,
      ),
      dividerColor: AppPalette.dark.borderLight,
    );
  }
}
