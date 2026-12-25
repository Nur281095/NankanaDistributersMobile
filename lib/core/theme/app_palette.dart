import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Semantic colors for app-owned surfaces and text.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({required this.isDark});

  static const light = AppPalette(isDark: false);
  static const dark = AppPalette(isDark: true);
  final bool isDark;

  static AppPalette of(BuildContext context) =>
      Theme.of(context).extension<AppPalette>() ?? light;

  Color get pageBackground =>
      isDark ? const Color(0xFF101817) : AppColors.pageBackground;
  Color get pageBackgroundCool =>
      isDark ? const Color(0xFF101817) : AppColors.pageBackgroundCool;
  Color get surface => isDark ? const Color(0xFF1B2725) : AppColors.surface;
  Color get surfaceTint =>
      isDark ? const Color(0xFF21312E) : AppColors.surfaceTint;
  Color get surfaceMuted =>
      isDark ? const Color(0xFF2B3A37) : AppColors.surfaceMuted;
  Color get surfaceReadonly =>
      isDark ? const Color(0xFF26332F) : AppColors.surfaceReadonly;
  Color get textPrimary =>
      isDark ? const Color(0xFFE4EFEB) : AppColors.textPrimary;
  Color get textInk => isDark ? const Color(0xFFE4EFEB) : AppColors.textInk;
  Color get textSecondary =>
      isDark ? const Color(0xFFBDCFC9) : AppColors.textSecondary;
  Color get textTertiary =>
      isDark ? const Color(0xFF9DB1AA) : AppColors.textTertiary;
  Color get brandDark => isDark ? const Color(0xFF8FD3CA) : AppColors.brandDark;
  Color get brandPrimary =>
      isDark ? const Color(0xFF82CCC2) : AppColors.brandPrimary;
  Color get borderDefault =>
      isDark ? const Color(0xFF536861) : AppColors.borderDefault;
  Color get borderLight =>
      isDark ? const Color(0xFF3A4B46) : AppColors.borderLight;
  Color get borderCard =>
      isDark ? const Color(0xFF40534D) : AppColors.borderCard;
  Color get danger => isDark ? const Color(0xFFFFB4AB) : AppColors.danger;
  Color get success => isDark ? const Color(0xFF8CDBA3) : AppColors.success;
  Color get warningText =>
      isDark ? const Color(0xFFFFC777) : AppColors.warningText;
  Color get disabledBg =>
      isDark ? const Color(0xFF344640) : AppColors.disabledBg;
  Color get skeletonBg =>
      isDark ? const Color(0xFF344640) : AppColors.skeletonBg;
  Color get alertBannerBg =>
      isDark ? const Color(0xFF203B34) : AppColors.alertBannerBg;
  Color get alertBannerBorder =>
      isDark ? const Color(0xFF496C60) : AppColors.alertBannerBorder;
  Color get errorBannerBg =>
      isDark ? const Color(0xFF5C2928) : AppColors.errorBannerBg;
  Color get errorBannerBorder =>
      isDark ? const Color(0xFF98504A) : AppColors.errorBannerBorder;
  Color get errorBannerTitle =>
      isDark ? const Color(0xFFFFDAD6) : AppColors.errorBannerTitle;
  Color get successBg => isDark ? const Color(0xFF254534) : AppColors.successBg;
  Color get successBorder =>
      isDark ? const Color(0xFF47745A) : AppColors.successBorder;
  Color get warningBg => isDark ? const Color(0xFF4C3A20) : AppColors.warningBg;
  Color get warningBorder =>
      isDark ? const Color(0xFF806036) : AppColors.warningBorder;
  Color get dangerBgSoft =>
      isDark ? const Color(0xFF522B2B) : AppColors.dangerBgSoft;
  Color get dangerBorderSoft =>
      isDark ? const Color(0xFF814641) : AppColors.dangerBorderSoft;
  Color get radioSelectedBg =>
      isDark ? const Color(0xFF25463D) : AppColors.radioSelectedBg;
  Color get statusPackedBg =>
      isDark ? const Color(0xFF323B66) : AppColors.statusPackedBg;
  Color get statusPackedText =>
      isDark ? const Color(0xFFC8D0FF) : AppColors.statusPackedText;
  Color get statusOnWayBg =>
      isDark ? const Color(0xFF4C3A20) : AppColors.statusOnWayBg;
  Color get statusOnWayText =>
      isDark ? const Color(0xFFFFCF92) : AppColors.statusOnWayText;
  Color get statusReceivedBg =>
      isDark ? const Color(0xFF243F60) : AppColors.statusReceivedBg;
  Color get statusReceivedText =>
      isDark ? const Color(0xFFB6D4FF) : AppColors.statusReceivedText;
  Color get statusPaidBg =>
      isDark ? const Color(0xFF254534) : AppColors.statusPaidBg;
  Color get statusPaidText =>
      isDark ? const Color(0xFF9BE1B2) : AppColors.statusPaidText;
  Color get statusPendingChipBg =>
      isDark ? const Color(0xFF344640) : AppColors.statusPendingChipBg;

  @override
  AppPalette copyWith({bool? isDark}) =>
      AppPalette(isDark: isDark ?? this.isDark);

  @override
  AppPalette lerp(covariant AppPalette? other, double t) =>
      other == null || t < .5 ? this : other;
}
