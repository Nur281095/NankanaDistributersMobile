import 'package:nankana_distributers_mobile/core/theme/app_palette.dart';
import 'package:flutter/material.dart';

import '../../theme/app_radius.dart';
import '../../theme/app_shadows.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';

/// Inline error banner shown above auth forms (e.g. "Invalid credentials"
/// on Login — Figma node 1:322).
class ErrorBanner extends StatelessWidget {
  const ErrorBanner({super.key, required this.title, required this.message});

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: AppPalette.of(context).errorBannerBg,
        border: Border.all(color: AppPalette.of(context).errorBannerBorder),
        borderRadius: AppRadius.smRadius,
        boxShadow: AppShadows.soft,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.error,
            size: 20,
            color: AppPalette.of(context).errorBannerTitle,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTypography.bodySemibold(
                    color: AppPalette.of(context).errorBannerTitle,
                  ).copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  message,
                  style: AppTypography.bodyRegular(
                    color: AppPalette.of(
                      context,
                    ).errorBannerTitle.withValues(alpha: 0.8),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
