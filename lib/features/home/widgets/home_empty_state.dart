import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';
import '../data/home_mock_data.dart';

/// Home empty state — Figma `1:806`.
class HomeEmptyState extends StatelessWidget {
  const HomeEmptyState({super.key, this.onBrowseCatalog});

  final VoidCallback? onBrowseCatalog;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 256,
              height: 256,
              decoration: const BoxDecoration(
                color: AppColors.surfaceReadonly,
                shape: BoxShape.circle,
              ),
              clipBehavior: Clip.antiAlias,
              child: Opacity(
                opacity: 0.9,
                child: Image.asset(
                  HomeMockData.emptyIllustration,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const Icon(
                    Icons.inventory_2_outlined,
                    size: 64,
                    color: AppColors.textTertiary,
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Products coming soon',
              style: AppTypography.h1(color: AppColors.textInk),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'We are currently updating our digital shelves\n'
              'with the latest wholesale FMCG inventory.\n'
              'Please check back shortly to view our updated\n'
              'catalog and pricing.',
              style: AppTypography.bodyRegular(),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xxl),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 280),
              child: SizedBox(
                height: 48,
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: onBrowseCatalog,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.brandDark,
                    foregroundColor: Colors.white,
                    shape: const StadiumBorder(),
                  ),
                  icon: const Icon(Icons.grid_view, size: 18),
                  label: Text(
                    'Browse Catalog',
                    style: AppTypography.bodySemibold(color: Colors.white),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
