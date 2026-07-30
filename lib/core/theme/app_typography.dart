import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Text styles mapped 1:1 from the Figma component library ("Inter" family
/// at various weights/sizes). Use [AppTypography.textTheme] to wire these
/// into [ThemeData], or reach for an individual style directly when a
/// widget needs one outside of the default text theme slots.
///
/// The `fontFamily: 'Inter'` below is intentionally a plain [TextStyle]
/// (not `google_fonts`): if 'Inter' isn't declared/bundled yet, Flutter
/// silently falls back to the platform default font at the same
/// size/weight — it never throws or blocks on network, which matters
/// because this app must keep working offline. Once real Inter `.ttf`
/// files are added (see `docs/DESIGN_RULES.md` §7), this starts resolving
/// to the real typeface with zero code changes.
abstract final class AppTypography {
  static const String fontFamily = 'Inter';

  static TextStyle _inter({
    required double fontSize,
    required FontWeight weight,
    required double height,
    double? letterSpacing,
    Color color = AppColors.textPrimary,
  }) {
    return TextStyle(
      fontFamily: fontFamily,
      fontSize: fontSize,
      fontWeight: weight,
      height: height / fontSize,
      letterSpacing: letterSpacing,
      color: color,
    );
  }

  /// Doc-only heading (32/40 Bold). Not used inside the mobile app itself.
  static TextStyle displayH2({Color color = AppColors.brandDark}) => _inter(
        fontSize: 32,
        weight: FontWeight.w700,
        height: 40,
        letterSpacing: -0.64,
        color: color,
      );

  /// Page / top-app-bar title (24/32 Bold).
  static TextStyle h1({Color color = AppColors.brandDark}) => _inter(
        fontSize: 24,
        weight: FontWeight.w700,
        height: 32,
        color: color,
      );

  /// Section title (22/28 Bold).
  static TextStyle h3({Color color = AppColors.brandDark}) => _inter(
        fontSize: 22,
        weight: FontWeight.w700,
        height: 28,
        color: color,
      );

  /// Card / product title (18/22.5 SemiBold).
  static TextStyle h4({Color color = AppColors.textPrimary}) => _inter(
        fontSize: 18,
        weight: FontWeight.w600,
        height: 22.5,
        color: color,
      );

  /// Labels & button text (14/20 SemiBold).
  static TextStyle bodySemibold({Color color = AppColors.textPrimary}) =>
      _inter(fontSize: 14, weight: FontWeight.w600, height: 20, color: color);

  /// Standard body copy (14/20 Regular).
  static TextStyle bodyRegular({Color color = AppColors.textSecondary}) =>
      _inter(fontSize: 14, weight: FontWeight.w400, height: 20, color: color);

  /// Input field text (16, Regular, natural line height).
  static TextStyle input({Color color = AppColors.textPrimary}) => _inter(
        fontSize: 16,
        weight: FontWeight.w400,
        height: 20,
        color: color,
      );

  /// Captions / hints / helper text (12/16 Regular).
  static TextStyle caption({Color color = AppColors.textSecondary}) =>
      _inter(fontSize: 12, weight: FontWeight.w400, height: 16, color: color);

  /// Bottom nav label — inactive (11/13.75 Regular).
  static TextStyle navLabel({Color color = AppColors.textSecondary}) =>
      _inter(fontSize: 11, weight: FontWeight.w400, height: 13.75, color: color);

  /// Bottom nav label — active (11/13.75 Bold).
  static TextStyle navLabelActive({Color color = AppColors.brandDark}) =>
      _inter(fontSize: 11, weight: FontWeight.w700, height: 13.75, color: color);

  /// Maps the scale above onto Flutter's [TextTheme] slots so
  /// `Theme.of(context).textTheme.*` works everywhere without importing
  /// this class directly.
  static TextTheme get textTheme => TextTheme(
        headlineMedium: displayH2(),
        headlineSmall: h1(),
        titleLarge: h3(),
        titleMedium: h4(),
        labelLarge: bodySemibold(),
        bodyMedium: bodyRegular(),
        bodyLarge: input(),
        bodySmall: caption(),
        labelSmall: navLabel(),
      );
}
