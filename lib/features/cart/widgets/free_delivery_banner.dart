import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';
import '../models/cart_models.dart';

/// Free delivery progress card — Figma `1:1653`.
class FreeDeliveryBanner extends StatelessWidget {
  const FreeDeliveryBanner({
    super.key,
    required this.progress,
    required this.remaining,
    required this.unlocked,
  });

  final double progress;
  final double remaining;
  final bool unlocked;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg + 1),
      decoration: BoxDecoration(
        color: AppPalette.of(context).surface,
        borderRadius: AppRadius.smRadius,
        border: Border.all(color: AppPalette.of(context).borderDefault),
        boxShadow: AppShadows.soft,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Free Delivery Progress',
                      style: AppTypography.bodySemibold(
                        color: AppPalette.of(context).textInk,
                      ).copyWith(letterSpacing: 0.28),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      unlocked
                          ? 'Free delivery unlocked'
                          : 'Add ${formatRs(remaining)} more for free delivery',
                      style:
                          AppTypography.caption(
                            color: AppPalette.of(context).textSecondary,
                          ).copyWith(
                            fontWeight: FontWeight.w500,
                            letterSpacing: 0.48,
                          ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Icon(
                Icons.local_shipping_outlined,
                size: 22,
                color: unlocked
                    ? AppPalette.of(context).success
                    : AppColors.accentOrangeAlt,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          ClipRRect(
            borderRadius: AppRadius.pillRadius,
            child: SizedBox(
              height: 8,
              width: double.infinity,
              child: LinearProgressIndicator(
                value: progress.clamp(0.0, 1.0),
                backgroundColor: AppPalette.of(context).borderDefault,
                color: unlocked
                    ? AppPalette.of(context).success
                    : AppColors.accentOrangeAlt,
                minHeight: 8,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
