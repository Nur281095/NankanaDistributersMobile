import 'package:flutter/material.dart';

/// Design tokens extracted from the Figma "Component Library Reference"
/// frame (node 1:2). Keep this file as the single source of truth for
/// color values — do not hardcode hex codes anywhere else in the app.
///
/// See `docs/DESIGN_RULES.md` for the full rationale and Figma mapping.
abstract final class AppColors {
  // Brand
  static const Color brandDark = Color(0xFF00443E);
  static const Color brandPrimary = Color(0xFF0F5D56);

  // Text
  static const Color textPrimary = Color(0xFF121E1C);
  static const Color textSecondary = Color(0xFF3F4947);
  static const Color textTertiary = Color(0xFF6F7977);
  static const Color textOnAccent = Color(0xFF172321);
  static const Color textOnDark = Colors.white;

  // Surfaces
  static const Color pageBackground = Color(0xFFF6F7F5);
  /// Slightly cooler page bg used on auth/bootstrap screens (#F7FAFB).
  static const Color pageBackgroundCool = Color(0xFFF7FAFB);
  static const Color surface = Colors.white;
  static const Color surfaceTint = Color(0xFFEFFCF9);
  static const Color surfaceMuted = Color(0xFFE6EAE8);
  static const Color surfaceReadonly = Color(0xFFF1F4F5);

  // Splash
  static const Color splashBackground = brandPrimary;
  static const Color splashSubtitle = Color(0xFF8FD3CA);
  static const Color splashGlow = Color(0xFF216961);

  // Auth CTAs / forms
  static const Color accentOrangeAlt = Color(0xFFFCAA46);
  static const Color textOnOrange = Color(0xFF6D4100);
  static const Color textInk = Color(0xFF181C1D);

  // Error banner (login invalid credentials)
  static const Color errorBannerBg = Color(0xFFFFDAD6);
  static const Color errorBannerBorder = Color(0xFFFFB4AB);
  static const Color errorBannerTitle = Color(0xFF93000A);

  // Borders
  static const Color borderDefault = Color(0xFFBEC9C6);
  static const Color borderLight = Color(0xFFD8E5E2);
  static const Color borderCard = Color(0xFFDDE3E1);

  // Accent / semantic
  static const Color accentOrange = Color(0xFFF4A340);
  static const Color success = Color(0xFF2F7D4A);
  static const Color successBg = Color(0x262F7D4A); // 15% alpha
  static const Color successBorder = Color(0x332F7D4A); // 20% alpha

  static const Color warningText = Color(0xFF885200);
  static const Color warningBg = Color(0x26F4A340); // 15% alpha
  static const Color warningBorder = Color(0x33F4A340); // 20% alpha

  static const Color danger = Color(0xFFBA1A1A);
  static const Color dangerBgSoft = Color(0x1ABA1A1A); // 10% alpha
  static const Color dangerBorderSoft = Color(0x33BA1A1A); // 20% alpha

  static const Color disabledBg = Color(0xFFD8E5E2);
  static const Color skeletonBg = Color(0xFFD8E5E2);

  static const Color alertBannerBg = Color(0xFFE6F4F0);
  static const Color alertBannerBorder = Color(0x330F5D56); // 20% alpha

  static const Color radioSelectedBg = Color(0x0D0F5D56); // 5% alpha

  static const Color whatsapp = Color(0xFF25D366);

  /// Order/shipment status → color mapping used by [StatusBadge].
  static const Color delivered = success;
  static const Color pendingProcessing = warningText;
  static const Color cancelled = danger;

  // Order fulfillment chips (Phase 6)
  static const Color statusPackedBg = Color(0xFFE0E7FF);
  static const Color statusPackedText = Color(0xFF3730A3);
  static const Color statusOnWayBg = Color(0xFFFEF3C7);
  static const Color statusOnWayText = Color(0xFF92400E);
  static const Color statusReceivedBg = Color(0xFFDBEAFE);
  static const Color statusReceivedText = Color(0xFF1E40AF);
  static const Color statusPaidBg = Color(0xFFDCFCE7);
  static const Color statusPaidText = Color(0xFF166534);
  static const Color statusPendingChipBg = Color(0xFFE6E9EA);
}
