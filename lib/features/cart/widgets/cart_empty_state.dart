import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';

/// Centered empty cart — Figma `1:1798`.
class CartEmptyState extends StatelessWidget {
  const CartEmptyState({super.key, this.onBrowseCatalog});

  final VoidCallback? onBrowseCatalog;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.xl,
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 448),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 192,
                      height: 192,
                      decoration: BoxDecoration(
                        color: AppPalette.of(context).surfaceMuted,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.shopping_cart_outlined,
                        size: 64,
                        color: AppPalette.of(context).textTertiary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    Text(
                      'Your cart is empty',
                      style: AppTypography.h1(
                        color: AppPalette.of(context).textInk,
                      ).copyWith(fontSize: 24, height: 32 / 24),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      "Looks like you haven't added any\n"
                      'wholesale brands to your order yet.',
                      style: AppTypography.bodyRegular(
                        color: AppPalette.of(context).textSecondary,
                      ).copyWith(fontSize: 16, height: 24 / 16),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    SizedBox(
                      width: double.infinity,
                      height: AppSpacing.controlHeight,
                      child: FilledButton.icon(
                        onPressed: onBrowseCatalog,
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.brandDark,
                          foregroundColor: Colors.white,
                          shape: const StadiumBorder(),
                        ),
                        icon: const Icon(Icons.grid_view, size: 15),
                        label: Text(
                          'Browse Catalog',
                          style: AppTypography.bodySemibold(
                            color: Colors.white,
                          ).copyWith(letterSpacing: 0.28),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
