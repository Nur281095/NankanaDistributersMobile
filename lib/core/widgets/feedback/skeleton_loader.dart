import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_radius.dart';
import '../../theme/app_spacing.dart';

/// A single skeleton "bone" — a solid rounded block used to build custom
/// loading placeholders.
class SkeletonBox extends StatelessWidget {
  const SkeletonBox({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius = AppRadius.xsRadius,
  });

  final double width;
  final double height;
  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.skeletonBg,
        borderRadius: borderRadius,
      ),
    );
  }
}

/// List-row loading placeholder (avatar + two text lines + trailing
/// action), matching the "Loading State (Skeleton)" sample in Section 4.
class ListItemSkeleton extends StatelessWidget {
  const ListItemSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.borderDefault),
        borderRadius: AppRadius.smRadius,
      ),
      child: Row(
        children: [
          const SkeletonBox(width: 48, height: 48),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: const [
                SkeletonBox(width: 121.5, height: 16),
                SizedBox(height: AppSpacing.sm),
                SkeletonBox(width: 81, height: 12),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          const SkeletonBox(width: 64, height: 32),
        ],
      ),
    );
  }
}
