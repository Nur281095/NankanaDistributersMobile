import 'package:nankana_distributers_mobile/core/theme/app_palette.dart';
import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_radius.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';

/// Inline promo/alert banner (e.g. "Add PKR 5,400 more for Free
/// Delivery!") with an optional progress indicator, from Section 4 of the
/// component library.
class AlertBanner extends StatelessWidget {
  const AlertBanner({
    super.key,
    required this.message,
    this.icon = Icons.local_shipping_outlined,
    this.progress,
  });

  final String message;
  final IconData icon;

  /// 0.0–1.0. When null, the progress track is not rendered.
  final double? progress;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: AppPalette.of(context).alertBannerBg,
        border: Border.all(color: AppPalette.of(context).alertBannerBorder),
        borderRadius: AppRadius.smRadius,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: AppPalette.of(context).brandPrimary),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  message,
                  style: AppTypography.bodySemibold(
                    color: AppPalette.of(context).brandPrimary,
                  ),
                ),
                if (progress != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  ClipRRect(
                    borderRadius: AppRadius.pillRadius,
                    child: LinearProgressIndicator(
                      value: progress!.clamp(0, 1),
                      minHeight: 6,
                      backgroundColor: AppPalette.of(context).skeletonBg,
                      valueColor: const AlwaysStoppedAnimation(
                        AppColors.accentOrange,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
