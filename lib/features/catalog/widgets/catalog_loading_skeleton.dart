import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';
import '../../../core/widgets/feedback/skeleton_loader.dart';

/// Catalog loading skeleton (Figma `4:599`) — search bone, chips, company rows.
class CatalogLoadingSkeleton extends StatelessWidget {
  const CatalogLoadingSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        SkeletonBox(
          width: double.infinity,
          height: 48,
          borderRadius: AppRadius.smRadius,
        ),
        const SizedBox(height: AppSpacing.lg),
        SizedBox(
          height: 48,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: const [
              SkeletonBox(
                width: 96,
                height: 32,
                borderRadius: AppRadius.pillRadius,
              ),
              SizedBox(width: AppSpacing.sm),
              SkeletonBox(
                width: 128,
                height: 32,
                borderRadius: AppRadius.pillRadius,
              ),
              SizedBox(width: AppSpacing.sm),
              SkeletonBox(
                width: 80,
                height: 32,
                borderRadius: AppRadius.pillRadius,
              ),
              SizedBox(width: AppSpacing.sm),
              SkeletonBox(
                width: 112,
                height: 32,
                borderRadius: AppRadius.pillRadius,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        for (var i = 0; i < 6; i++) ...[
          if (i > 0) const SizedBox(height: AppSpacing.lg),
          const _CompanyRowSkeleton(),
        ],
      ],
    );
  }
}

class _CompanyRowSkeleton extends StatelessWidget {
  const _CompanyRowSkeleton();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: AppPalette.of(context).pageBackgroundCool,
        borderRadius: AppRadius.smRadius,
        border: Border.all(color: AppPalette.of(context).borderDefault),
      ),
      child: const Row(
        children: [
          SkeletonBox(
            width: 64,
            height: 64,
            borderRadius: AppRadius.pillRadius,
          ),
          SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonBox(width: 183, height: 20),
                SizedBox(height: AppSpacing.sm),
                SkeletonBox(width: 122, height: 16),
                SizedBox(height: AppSpacing.sm),
                SkeletonBox(width: 81, height: 16),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
