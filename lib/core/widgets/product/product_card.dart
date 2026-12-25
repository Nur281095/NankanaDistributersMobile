import 'package:nankana_distributers_mobile/core/theme/app_palette.dart';
import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_radius.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';
import '../media/app_image.dart';
import 'quantity_stepper.dart';

/// Stock badge variant for catalog / search grids.
enum ProductCardStock { inStock, lowStock, outOfStock }

/// Shared product tile for catalog grids, search, and the component library.
/// Always uses [QuantityStepper] when in stock (never an Add button).
class ProductCard extends StatelessWidget {
  const ProductCard({
    super.key,
    required this.brand,
    required this.title,
    required this.price,
    this.originalPrice,
    this.discountLabel,
    this.unitLabel,
    this.minOrderNote,
    this.imageUrl,
    this.imageAsset,
    this.inStock = true,
    this.stock = ProductCardStock.inStock,
    this.quantity = 0,
    this.onDecrement,
    this.onIncrement,
    this.onNotifyMe,
    this.onTap,
    this.showBrand = true,
    this.stepperHeight = AppSpacing.controlHeight,
    this.imageAspectRatio = 1,
  });

  final String brand;
  final String title;
  final String price;
  final String? originalPrice;
  final String? discountLabel;

  /// Optional trailing unit hint (e.g. `/ unit`). Omitted from the price
  /// row when sale prices are present to avoid overflow in narrow cards.
  final String? unitLabel;
  final String? minOrderNote;
  final String? imageUrl;
  final String? imageAsset;
  final bool inStock;
  final ProductCardStock stock;
  final int quantity;
  final FutureOr<void> Function()? onDecrement;
  final FutureOr<void> Function()? onIncrement;
  final VoidCallback? onNotifyMe;
  final VoidCallback? onTap;
  final bool showBrand;
  final double stepperHeight;
  final double imageAspectRatio;

  bool get _isOut => !inStock || stock == ProductCardStock.outOfStock;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final expandBody =
            constraints.hasBoundedHeight && constraints.maxHeight.isFinite;

        return Opacity(
          opacity: _isOut ? 0.75 : 1,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: _isOut
                  ? AppPalette.of(context).pageBackgroundCool
                  : AppPalette.of(context).surface,
              border: Border.all(color: AppPalette.of(context).borderCard),
              borderRadius: AppRadius.smRadius,
            ),
            child: ClipRRect(
              borderRadius: AppRadius.smRadius,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: expandBody ? MainAxisSize.max : MainAxisSize.min,
                children: [
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: onTap,
                    child: _buildImageArea(context),
                  ),
                  if (expandBody)
                    Expanded(child: _buildDetails(context, expandPrice: true))
                  else
                    _buildDetails(context, expandPrice: false),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  /// Title at top, price vertically centered in leftover space, stepper pinned
  /// to the bottom of the card body.
  Widget _buildDetails(BuildContext context, {required bool expandPrice}) {
    final titleBlock = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showBrand) ...[
            Text(
              brand.toUpperCase(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.caption(
                color: AppPalette.of(context).textSecondary,
              ).copyWith(letterSpacing: 0.3, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 2),
          ],
          SizedBox(
            height: 35,
            child: Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.bodySemibold(
                color: _isOut
                    ? AppPalette.of(context).textSecondary
                    : AppPalette.of(context).textInk,
              ).copyWith(height: 1.25, fontSize: 14),
            ),
          ),
        ],
      ),
    );

    final price = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: _buildPriceBlock(context),
    );

    final footer = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _isOut ? _buildNotifyButton(context) : _buildStepperRow(context),
        if (!_isOut && minOrderNote != null) ...[
          const SizedBox(height: AppSpacing.xs),
          Center(
            child: Text(
              minOrderNote!,
              style: AppTypography.caption(
                color: AppPalette.of(context).textSecondary,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ],
    );

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: expandPrice ? MainAxisSize.max : MainAxisSize.min,
        children: [
          titleBlock,
          if (expandPrice)
            Expanded(
              child: Align(alignment: Alignment.center, child: price),
            )
          else ...[
            const SizedBox(height: AppSpacing.sm),
            Center(child: price),
            const SizedBox(height: AppSpacing.sm),
          ],
          footer,
        ],
      ),
    );
  }

  Widget _buildImageArea(BuildContext context) {
    return AspectRatio(
      aspectRatio: imageAspectRatio,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ColoredBox(
            color: AppPalette.of(context).surface,
            child: _buildImage(context),
          ),
          Positioned(
            left: 8,
            top: 8,
            child: _StockBadge(
              stock: _isOut ? ProductCardStock.outOfStock : stock,
            ),
          ),
          if (!_isOut && discountLabel != null)
            Positioned(
              right: 8,
              top: 8,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: AppPalette.of(context).danger,
                  borderRadius: AppRadius.pillRadius,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  child: Text(
                    discountLabel!,
                    style: AppTypography.caption(color: Colors.white).copyWith(
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0.48,
                    ),
                  ),
                ),
              ),
            ),
          if (_isOut)
            Positioned.fill(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 0.5, sigmaY: 0.5),
                child: const ColoredBox(color: Color(0x80EFFCF9)),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildImage(BuildContext context) {
    final source = imageAsset ?? imageUrl;
    final Widget image = source == null || source.isEmpty
        ? Center(
            child: Icon(
              Icons.inventory_2_outlined,
              size: 40,
              color: AppPalette.of(context).textTertiary,
            ),
          )
        : AppImage(
            source,
            fit: BoxFit.cover,
            placeholder: Center(
              child: Icon(
                Icons.inventory_2_outlined,
                size: 40,
                color: AppPalette.of(context).textTertiary,
              ),
            ),
          );

    if (_isOut) {
      return ColorFiltered(
        colorFilter: const ColorFilter.matrix(<double>[
          0.2126,
          0.7152,
          0.0722,
          0,
          0,
          0.2126,
          0.7152,
          0.0722,
          0,
          0,
          0.2126,
          0.7152,
          0.0722,
          0,
          0,
          0,
          0,
          0,
          1,
          0,
        ]),
        child: image,
      );
    }
    return image;
  }

  /// Sale prices stack so narrow grid cells never overflow.
  /// Both regular and sale blocks are centered between title and stepper.
  Widget _buildPriceBlock(BuildContext context) {
    final onSale = originalPrice != null;
    final priceColor = _isOut
        ? AppPalette.of(context).textSecondary
        : (onSale
              ? AppPalette.of(context).danger
              : AppPalette.of(context).brandDark);

    final priceStyle = AppTypography.bodySemibold(color: priceColor).copyWith(
      fontSize: 18,
      height: 22 / 18,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.2,
    );

    if (!onSale) {
      return SizedBox(
        width: double.infinity,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: Text(
                price,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: priceStyle,
              ),
            ),
            if (unitLabel != null) ...[
              const SizedBox(width: 4),
              Text(
                unitLabel!,
                style: AppTypography.caption(
                  color: AppPalette.of(context).textSecondary,
                ),
              ),
            ],
          ],
        ),
      );
    }

    // Sale: red price + strikethrough original, both centered.
    return SizedBox(
      width: double.infinity,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            price,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: priceStyle,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: Text(
                  originalPrice!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: AppTypography.caption(
                    color: AppPalette.of(context).textSecondary,
                  ).copyWith(decoration: TextDecoration.lineThrough),
                ),
              ),
              if (unitLabel != null) ...[
                const SizedBox(width: 4),
                Text(
                  unitLabel!,
                  style: AppTypography.caption(
                    color: AppPalette.of(context).textSecondary,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStepperRow(BuildContext context) {
    return QuantityStepper(
      quantity: quantity,
      height: stepperHeight,
      onDecrement: onDecrement,
      onIncrement: onIncrement,
    );
  }

  Widget _buildNotifyButton(BuildContext context) {
    return SizedBox(
      height: stepperHeight,
      width: double.infinity,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppPalette.of(context).disabledBg,
          border: Border.all(color: AppPalette.of(context).borderDefault),
          borderRadius: AppRadius.xsRadius,
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: AppRadius.xsRadius,
            onTap: onNotifyMe,
            child: Center(
              child: Text(
                'Out of Stock',
                style: AppTypography.bodySemibold(
                  color: AppPalette.of(context).textSecondary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StockBadge extends StatelessWidget {
  const _StockBadge({required this.stock});

  final ProductCardStock stock;

  @override
  Widget build(BuildContext context) {
    switch (stock) {
      case ProductCardStock.inStock:
        return DecoratedBox(
          decoration: BoxDecoration(
            color: AppPalette.of(context).brandPrimary,
            borderRadius: AppRadius.xsRadius,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            child: Text(
              'IN STOCK',
              style: AppTypography.caption(
                color: AppColors.splashSubtitle,
              ).copyWith(letterSpacing: 0.3, fontWeight: FontWeight.w500),
            ),
          ),
        );
      case ProductCardStock.lowStock:
        return DecoratedBox(
          decoration: BoxDecoration(
            color: const Color(0xFFFFDCBB),
            borderRadius: AppRadius.xsRadius,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            child: Text(
              'LOW STOCK',
              style: AppTypography.caption(
                color: const Color(0xFF2B1700),
              ).copyWith(letterSpacing: 0.3, fontWeight: FontWeight.w500),
            ),
          ),
        );
      case ProductCardStock.outOfStock:
        return DecoratedBox(
          decoration: BoxDecoration(
            color: const Color(0xFFD7DADB),
            borderRadius: AppRadius.xsRadius,
            border: Border.all(color: AppPalette.of(context).textTertiary),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
            child: Text(
              'OUT OF STOCK',
              style: AppTypography.caption(
                color: AppPalette.of(context).textSecondary,
              ).copyWith(letterSpacing: 0.3, fontWeight: FontWeight.w500),
            ),
          ),
        );
    }
  }
}
