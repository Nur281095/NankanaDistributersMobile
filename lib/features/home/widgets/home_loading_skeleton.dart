import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';
import '../../../core/widgets/feedback/skeleton_loader.dart';
import 'home_product_card.dart';
import 'home_sections.dart';

/// Home loading skeleton — Figma `1:594`.
class HomeLoadingSkeleton extends StatelessWidget {
  const HomeLoadingSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final cardWidth = HomeProductCard.widthForRail(context);
    final railHeight = HomeProductRail.railHeightFor(cardWidth);

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        SkeletonBox(
          width: double.infinity,
          height: 192,
          borderRadius: BorderRadius.circular(12),
        ),
        const SizedBox(height: AppSpacing.lg),
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            SkeletonBox(width: 128, height: 24),
            SkeletonBox(width: 64, height: 16),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        SizedBox(
          height: railHeight,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: 3,
            separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.lg),
            itemBuilder: (_, _) => _ProductCardSkeleton(width: cardWidth),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            SkeletonBox(width: 160, height: 24),
            SkeletonBox(width: 64, height: 16),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        const _BentoSkeleton(),
      ],
    );
  }
}

class _ProductCardSkeleton extends StatelessWidget {
  const _ProductCardSkeleton({required this.width});

  final double width;

  @override
  Widget build(BuildContext context) {
    final imageWidth = width - 18;
    final imageHeight = imageWidth / HomeProductCard.imageAspectRatio;

    return SizedBox(
      width: width,
      height: HomeProductCard.heightFor(width),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppRadius.smRadius,
          border: Border.all(color: AppColors.borderDefault),
        ),
        child: Padding(
          padding: const EdgeInsets.all(9),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: imageWidth,
                height: imageHeight,
                decoration: BoxDecoration(
                  color: AppColors.skeletonBg,
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              SkeletonBox(width: width * 0.66, height: 16),
              const SizedBox(height: 2),
              SkeletonBox(width: width * 0.85, height: 40),
              const SizedBox(height: 4),
              SkeletonBox(width: width * 0.4, height: 20),
              const SizedBox(height: 4),
              SkeletonBox(width: width * 0.5, height: 24),
              const SizedBox(height: 16 + AppSpacing.sm),
              SkeletonBox(
                width: width - 18,
                height: HomeProductCard.stepperHeight,
                borderRadius: AppRadius.xsRadius,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BentoSkeleton extends StatelessWidget {
  const _BentoSkeleton();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Container(
                height: 160,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.borderDefault),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                children: [
                  Container(
                    height: 76,
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.borderDefault),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Container(
                    height: 76,
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.borderDefault),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Container(
          height: 80,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.borderDefault),
          ),
        ),
      ],
    );
  }
}
