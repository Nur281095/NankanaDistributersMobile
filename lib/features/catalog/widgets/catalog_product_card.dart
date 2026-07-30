import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';
import '../../../core/widgets/product/product_card.dart';
import '../models/catalog_models.dart';

/// Catalog/search adapter around shared [ProductCard] (stepper, no Add CTA).
class CatalogProductCard extends StatelessWidget {
  const CatalogProductCard({
    super.key,
    required this.product,
    this.quantity = 0,
    this.onTap,
    this.onIncrement,
    this.onDecrement,
    this.onNotifyMe,
    this.showBrand = true,
    this.compact = false,
    this.showUnitSuffix = false,
  });

  final CatalogProduct product;
  final int quantity;
  final VoidCallback? onTap;
  final VoidCallback? onIncrement;
  final VoidCallback? onDecrement;
  final VoidCallback? onNotifyMe;
  final bool showBrand;
  final bool compact;
  final bool showUnitSuffix;

  ProductCardStock get _stock => switch (product.stockState) {
        CatalogStockState.inStock => ProductCardStock.inStock,
        CatalogStockState.lowStock => ProductCardStock.lowStock,
        CatalogStockState.outOfStock => ProductCardStock.outOfStock,
      };

  @override
  Widget build(BuildContext context) {
    return ProductCard(
      brand: product.brandName,
      title: product.name,
      price: product.priceLabel,
      originalPrice: product.originalPriceLabel,
      discountLabel: product.discountLabel,
      unitLabel: showUnitSuffix
          ? (compact ? '/ unit' : product.unit)
          : (compact ? null : product.unit),
      imageAsset: product.imageAsset,
      inStock: product.inStock,
      stock: _stock,
      quantity: quantity,
      onIncrement: onIncrement,
      onDecrement: onDecrement,
      onNotifyMe: onNotifyMe,
      onTap: onTap,
      showBrand: showBrand,
      stepperHeight: compact ? 36 : AppSpacing.controlHeight,
      imageAspectRatio: compact ? 1 : 171 / 169,
    );
  }
}
