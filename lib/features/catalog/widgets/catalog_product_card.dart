import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';
import '../../../core/widgets/product/product_card.dart';
import '../../home/models/home_models.dart';
import '../../home/widgets/home_product_card.dart';
import '../models/catalog_models.dart';

/// Catalog/search product adapter. Catalog grids can opt into the exact
/// dashboard [HomeProductCard] presentation.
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
    this.dashboardStyle = false,
  });

  final CatalogProduct product;
  final int quantity;
  final VoidCallback? onTap;
  final FutureOr<void> Function()? onIncrement;
  final FutureOr<void> Function()? onDecrement;
  final VoidCallback? onNotifyMe;
  final bool showBrand;
  final bool compact;
  final bool showUnitSuffix;
  final bool dashboardStyle;

  ProductCardStock get _stock => switch (product.stockState) {
    CatalogStockState.inStock => ProductCardStock.inStock,
    CatalogStockState.lowStock => ProductCardStock.lowStock,
    CatalogStockState.outOfStock => ProductCardStock.outOfStock,
  };

  @override
  Widget build(BuildContext context) {
    if (dashboardStyle) {
      final homeProduct = HomeProduct(
        id: product.id,
        brand: product.brandName,
        name: product.name,
        unit: product.unit,
        priceLabel: product.priceLabel,
        imageAsset: product.imageAsset,
        unitPrice: product.unitPrice,
        originalPriceLabel: product.originalPriceLabel,
        discountLabel: product.discountLabel,
        sku: product.sku,
        category: product.categoryLabel,
        inStock: product.inStock,
        stockQuantity: product.stockQuantity,
        itemsPerCarton: product.itemsPerCarton,
        packLabel: product.packLabel,
        brandId: int.tryParse(product.brandId),
        companyId: int.tryParse(product.companyId),
      );

      return LayoutBuilder(
        builder: (context, constraints) => HomeProductCard(
          product: homeProduct,
          width: constraints.maxWidth,
          quantity: quantity,
          onTap: onTap,
          onIncrement: onIncrement,
          onDecrement: onDecrement,
        ),
      );
    }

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
