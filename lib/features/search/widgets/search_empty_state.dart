import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';
import '../../../core/widgets/buttons/app_button.dart';

/// Search empty results (Figma `4:442`).
class SearchEmptyState extends StatelessWidget {
  const SearchEmptyState({
    super.key,
    required this.query,
    required this.onClear,
    required this.onCategoryTap,
  });

  static const suggestedCategories = [
    'Dairy',
    'Beverages',
    'Snacks',
    'Personal Care',
    'Home Care',
  ];

  final String query;
  final VoidCallback onClear;
  final ValueChanged<String> onCategoryTap;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      children: [
        const SizedBox(height: 48),
        Center(
          child: SizedBox(
            width: 256,
            height: 256,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 220,
                  height: 220,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppPalette.of(
                      context,
                    ).brandPrimary.withValues(alpha: 0.2),
                  ),
                ),
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.asset(
                    'assets/images/catalog/search_empty.jpg',
                    width: 192,
                    height: 192,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Icon(
                      Icons.search_off,
                      size: 72,
                      color: AppPalette.of(context).textTertiary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        Text(
          'No products found',
          textAlign: TextAlign.center,
          style: AppTypography.h1(color: AppPalette.of(context).textInk),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          query.isEmpty
              ? 'We couldn’t find any products matching your search. '
                    'Please try different keywords.'
              : 'We couldn’t find any products matching “$query”. '
                    'Please try different keywords.',
          textAlign: TextAlign.center,
          style: AppTypography.input(
            color: AppPalette.of(context).textSecondary,
          ).copyWith(height: 24 / 16),
        ),
        const SizedBox(height: AppSpacing.xxl),
        AppButton(
          label: 'Clear Search',
          variant: AppButtonVariant.secondary,
          icon: Icons.refresh,
          onPressed: onClear,
        ),
        const SizedBox(height: AppSpacing.xxl),
        Text(
          'SUGGESTED CATEGORIES',
          textAlign: TextAlign.center,
          style: AppTypography.caption(
            color: AppPalette.of(context).textSecondary,
          ).copyWith(fontWeight: FontWeight.w500, letterSpacing: 0.6),
        ),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final cat in suggestedCategories)
              ActionChip(
                label: Text(cat),
                backgroundColor: AppPalette.of(context).surfaceMuted,
                side: BorderSide(color: AppPalette.of(context).borderDefault),
                shape: const StadiumBorder(),
                onPressed: () => onCategoryTap(cat),
                labelStyle: AppTypography.bodyRegular(
                  color: AppPalette.of(context).textInk,
                ),
              ),
          ],
        ),
      ],
    );
  }
}
