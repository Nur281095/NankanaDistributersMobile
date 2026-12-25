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
            itemCount: 2,
            separatorBuilder: (_, _) =>
                const SizedBox(width: HomeProductRail.columnGap),
            itemBuilder: (_, _) => _ProductColumnSkeleton(width: cardWidth),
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

class _ProductColumnSkeleton extends StatelessWidget {
  const _ProductColumnSkeleton({required this.width});

  final double width;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Column(
        children: [
          _ProductCardSkeleton(width: width),
          const SizedBox(height: HomeProductRail.rowGap),
          _ProductCardSkeleton(width: width),
        ],
      ),
    );
  }
}

class _ProductCardSkeleton extends StatelessWidget {
  const _ProductCardSkeleton({required this.width});

  final double width;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: HomeProductCard.heightFor(width),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppPalette.of(context).surface,
          borderRadius: AppRadius.smRadius,
          border: Border.all(color: AppPalette.of(context).borderDefault),
        ),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SkeletonBox(width: 40, height: 16),
              const Spacer(),
              SkeletonBox(width: width * 0.45, height: 12),
              const SizedBox(height: 4),
              SkeletonBox(width: width * 0.85, height: 28),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(child: SkeletonBox(width: width * 0.4, height: 18)),
                  const SizedBox(width: 8),
                  const SkeletonBox(
                    width: HomeProductCard.stepperHeight,
                    height: HomeProductCard.stepperHeight,
                    borderRadius: AppRadius.pillRadius,
                  ),
                ],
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
                  color: AppPalette.of(context).surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppPalette.of(context).borderDefault,
                  ),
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
                      color: AppPalette.of(context).surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppPalette.of(context).borderDefault,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Container(
                    height: 76,
                    decoration: BoxDecoration(
                      color: AppPalette.of(context).surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppPalette.of(context).borderDefault,
                      ),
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
            color: AppPalette.of(context).surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppPalette.of(context).borderDefault),
          ),
        ),
      ],
    );
  }
}
