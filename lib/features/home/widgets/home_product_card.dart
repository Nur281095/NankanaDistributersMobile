import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';
import '../../../core/widgets/product/quantity_stepper.dart';
import '../models/home_models.dart';

/// Home-rail product card. Width defaults to ~1.5 cards visible on screen.
/// Image uses width:height = 1:0.75 to keep the card compact.
class HomeProductCard extends StatelessWidget {
  const HomeProductCard({
    super.key,
    required this.product,
    this.width,
    this.quantity = 0,
    this.onIncrement,
    this.onDecrement,
    this.onLockedTap,
  });

  final HomeProduct product;
  final double? width;
  final int quantity;
  final VoidCallback? onIncrement;
  final VoidCallback? onDecrement;
  final VoidCallback? onLockedTap;

  /// Horizontal padding inside the card (9 + 9).
  static const double _pad = 9;

  /// Compact stepper height on home cards.
  static const double stepperHeight = 36;

  /// Image aspect: width / height = 1 / 0.75.
  static const double imageAspectRatio = 1 / 0.75;

  /// Card width so roughly 1.5 cards peek in a horizontal rail.
  static double widthForRail(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    const gap = AppSpacing.lg;
    const leading = AppSpacing.lg;
    return (screenWidth - leading - gap) / 1.5;
  }

  /// Exact outer height for a card of [cardWidth] (unlocked / cartable).
  static double heightFor(double cardWidth) {
    final imageWidth = cardWidth - (_pad * 2);
    final imageHeight = imageWidth / imageAspectRatio;
    // Gaps + brand(16) + name(40) + unit(20) + price(24) + strike(16) + stepper
    const body = 8 + // after image
        16 + // brand
        2 +
        40 + // name
        4 + // before unit
        20 + // unit
        4 + // before price
        24 + // price
        16 + // strike / spacer
        8 + // before stepper
        stepperHeight;
    return (_pad * 2) + imageHeight + body;
  }

  @override
  Widget build(BuildContext context) {
    final cardWidth = width ?? widthForRail(context);
    final imageWidth = cardWidth - (_pad * 2);
    final imageHeight = imageWidth / imageAspectRatio;

    return SizedBox(
      width: cardWidth,
      height: heightFor(cardWidth),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppRadius.smRadius,
          border: Border.all(color: const Color(0xFFE0E3E4)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0D000000),
              offset: Offset(0, 2),
              blurRadius: 2,
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(_pad),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: imageWidth,
                height: imageHeight,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: ColoredBox(
                          color: AppColors.surfaceMuted,
                          child: Image.asset(
                            product.imageAsset,
                            fit: BoxFit.contain,
                            errorBuilder: (_, _, _) => Icon(
                              Icons.inventory_2_outlined,
                              color: AppColors.brandPrimary.withValues(
                                alpha: 0.4,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (product.discountLabel != null)
                      Positioned(
                        left: 8,
                        top: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.accentOrangeAlt,
                            borderRadius: BorderRadius.circular(2),
                          ),
                          child: Text(
                            product.discountLabel!,
                            style: AppTypography.caption(
                              color: AppColors.textOnOrange,
                            ).copyWith(fontWeight: FontWeight.w500),
                          ),
                        ),
                      ),
                    if (product.sku != null)
                      Positioned(
                        left: 6,
                        top: 6,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.surface.withValues(alpha: 0.92),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            'SKU: ${product.sku}',
                            style:
                                AppTypography.caption().copyWith(fontSize: 10),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                product.brand,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.caption(color: AppColors.textTertiary)
                    .copyWith(fontWeight: FontWeight.w500, height: 16 / 12),
              ),
              const SizedBox(height: 2),
              SizedBox(
                height: 40,
                child: Text(
                  product.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodySemibold(color: AppColors.textInk)
                      .copyWith(fontSize: 14, height: 20 / 14),
                ),
              ),
              if (product.locked) ...[
                const SizedBox(height: 4),
                Text(
                  product.category ?? '',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.caption(),
                ),
                Text.rich(
                  TextSpan(
                    style: AppTypography.caption(),
                    children: [
                      const TextSpan(text: 'Est. Retail '),
                      TextSpan(
                        text: product.msrpLabel ?? '',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const Spacer(),
                Align(
                  alignment: Alignment.centerRight,
                  child: IconButton(
                    onPressed: onLockedTap,
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.surfaceMuted,
                      fixedSize: const Size(36, 36),
                    ),
                    icon: const Icon(Icons.lock_outline, size: 18),
                  ),
                ),
              ] else ...[
                const SizedBox(height: 4),
                SizedBox(
                  height: 20,
                  child: Text(
                    product.unit,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.bodyRegular(
                      color: AppColors.textSecondary,
                    ).copyWith(fontSize: 14, height: 20 / 14),
                  ),
                ),
                const SizedBox(height: 4),
                SizedBox(
                  height: 24,
                  child: Text(
                    product.priceLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.h1(color: AppColors.textInk).copyWith(
                      fontSize: 20,
                      height: 24 / 20,
                      letterSpacing: -0.2,
                    ),
                  ),
                ),
                SizedBox(
                  height: 16,
                  child: product.originalPriceLabel != null
                      ? Text(
                          product.originalPriceLabel!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.caption(
                            color: AppColors.textTertiary,
                          ).copyWith(
                            height: 16 / 12,
                            decoration: TextDecoration.lineThrough,
                          ),
                        )
                      : null,
                ),
                const SizedBox(height: AppSpacing.sm),
                QuantityStepper(
                  quantity: quantity,
                  height: stepperHeight,
                  onDecrement: quantity > 0 ? onDecrement : null,
                  onIncrement: onIncrement,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
