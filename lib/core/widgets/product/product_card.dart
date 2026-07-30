import 'dart:ui';

import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_radius.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';
import 'quantity_stepper.dart';

/// Product tile used in catalog grids/lists ("Section 3: Product Display
/// Grid"). Renders the in-stock (quantity stepper) and out-of-stock
/// (desaturated image + "Notify When Available") variants from Figma.
class ProductCard extends StatelessWidget {
  const ProductCard({
    super.key,
    required this.brand,
    required this.title,
    required this.price,
    this.originalPrice,
    this.discountLabel,
    this.minOrderNote,
    this.imageUrl,
    this.inStock = true,
    this.quantity = 0,
    this.onDecrement,
    this.onIncrement,
    this.onNotifyMe,
  });

  final String brand;
  final String title;
  final String price;
  final String? originalPrice;
  final String? discountLabel;
  final String? minOrderNote;
  final String? imageUrl;
  final bool inStock;
  final int quantity;
  final VoidCallback? onDecrement;
  final VoidCallback? onIncrement;
  final VoidCallback? onNotifyMe;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: inStock ? 1 : 0.75,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border.all(color: AppColors.borderCard),
          borderRadius: AppRadius.smRadius,
        ),
        child: ClipRRect(
          borderRadius: AppRadius.smRadius,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildImageArea(),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(brand, style: AppTypography.bodyRegular()),
                    const SizedBox(height: 2),
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.h4(),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    _buildPriceRow(),
                    const SizedBox(height: AppSpacing.sm),
                    inStock ? _buildStepperRow() : _buildNotifyButton(),
                    if (inStock && minOrderNote != null) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Center(
                        child: Text(minOrderNote!, style: AppTypography.caption()),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImageArea() {
    return SizedBox(
      height: 160,
      width: double.infinity,
      child: Stack(
        children: [
          Container(
            color: AppColors.disabledBg,
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Center(
              child: imageUrl != null
                  ? ColorFiltered(
                      colorFilter: inStock
                          ? const ColorFilter.mode(Colors.transparent, BlendMode.dst)
                          : const ColorFilter.matrix(<double>[
                              0.2126, 0.7152, 0.0722, 0, 0,
                              0.2126, 0.7152, 0.0722, 0, 0,
                              0.2126, 0.7152, 0.0722, 0, 0,
                              0, 0, 0, 1, 0,
                            ]),
                      child: Image.network(imageUrl!, fit: BoxFit.contain),
                    )
                  : const Icon(Icons.inventory_2_outlined,
                      size: 40, color: AppColors.textTertiary),
            ),
          ),
          if (inStock && discountLabel != null)
            Positioned(
              left: 8,
              top: 8,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.warningBg,
                  borderRadius: AppRadius.xsRadius,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.local_offer, size: 12, color: AppColors.accentOrange),
                      const SizedBox(width: 4),
                      Text(discountLabel!, style: AppTypography.caption(color: AppColors.accentOrange)),
                    ],
                  ),
                ),
              ),
            ),
          if (!inStock)
            Positioned.fill(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 0.5, sigmaY: 0.5),
                child: Container(
                  color: AppColors.surfaceTint.withValues(alpha: 0.5),
                  alignment: Alignment.center,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.surfaceTint,
                      border: Border.all(color: AppColors.danger),
                      borderRadius: AppRadius.xsRadius,
                      boxShadow: const [
                        BoxShadow(color: Color(0x0D000000), offset: Offset(0, 1), blurRadius: 1),
                      ],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 5),
                      child: Text('Out of Stock',
                          style: AppTypography.bodySemibold(color: AppColors.danger)),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPriceRow() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Text(
          price,
          style: AppTypography.bodySemibold(
            color: inStock ? AppColors.brandDark : AppColors.textSecondary,
          ),
        ),
        if (originalPrice != null) ...[
          const SizedBox(width: AppSpacing.sm),
          Text(
            originalPrice!,
            style: AppTypography.bodyRegular().copyWith(
              decoration: TextDecoration.lineThrough,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildStepperRow() {
    return QuantityStepper(
      quantity: quantity,
      onDecrement: onDecrement,
      onIncrement: onIncrement,
    );
  }

  Widget _buildNotifyButton() {
    return SizedBox(
      height: AppSpacing.controlHeight,
      width: double.infinity,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.disabledBg,
          border: Border.all(color: AppColors.borderDefault),
          borderRadius: AppRadius.xsRadius,
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: AppRadius.xsRadius,
            onTap: onNotifyMe,
            child: Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.notifications_none, size: 16, color: AppColors.textSecondary),
                  const SizedBox(width: AppSpacing.xs),
                  Text('Notify When Available', style: AppTypography.bodySemibold(color: AppColors.textSecondary)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
