import 'package:flutter/material.dart';

import '../../core/theme/theme.dart';
import '../../core/widgets/feedback/app_toast.dart';
import '../../core/widgets/navigation/app_top_bar.dart';
import '../../core/widgets/product/quantity_stepper.dart';
import 'data/catalog_mock_data.dart';
import 'models/catalog_models.dart';

/// Product detail (Figma `1:1469`).
class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({super.key, required this.productId});

  final String productId;

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int _page = 0;
  int _qty = 10;
  final _pageController = PageController();

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final product = CatalogMockData.productById(widget.productId);
    if (product == null) {
      return Scaffold(
        appBar: const AppBackTopBar(title: 'Product Details'),
        body: Center(
          child: Text(
            'Product not available',
            style: AppTypography.bodyRegular(),
          ),
        ),
      );
    }

    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final out = product.stockState == CatalogStockState.outOfStock;

    return Scaffold(
      backgroundColor: AppColors.surfaceReadonly,
      appBar: AppBackTopBar(
        title: 'Product Details',
        actions: [
          IconButton(
            icon: const Icon(Icons.ios_share, size: 20),
            onPressed: () => AppToast.warning(
              context,
              title: 'Share',
              message: 'Share lands when deep links are wired.',
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              children: [
                _Gallery(
                  images: product.images,
                  page: _page,
                  controller: _pageController,
                  onPageChanged: (i) => setState(() => _page = i),
                ),
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    children: [
                      _IdentityCard(product: product),
                      const SizedBox(height: AppSpacing.sm),
                      _PricingCard(product: product),
                      const SizedBox(height: AppSpacing.sm),
                      _DescriptionCard(product: product),
                    ],
                  ),
                ),
              ],
            ),
          ),
          DecoratedBox(
            decoration: const BoxDecoration(
              color: AppColors.surface,
              border: Border(top: BorderSide(color: AppColors.borderDefault)),
              boxShadow: [
                BoxShadow(
                  color: Color(0x0D000000),
                  offset: Offset(0, -4),
                  blurRadius: 6,
                ),
              ],
            ),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.lg,
                17,
                AppSpacing.lg,
                17 + bottomInset,
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: 160,
                    child: QuantityStepper(
                      quantity: _qty,
                      onDecrement: out || _qty <= 1
                          ? null
                          : () => setState(() => _qty--),
                      onIncrement: out || _qty >= 999
                          ? null
                          : () => setState(() => _qty++),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.lg),
                  Expanded(
                    child: SizedBox(
                      height: AppSpacing.controlHeight,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: out
                              ? const Color(0xFFE0E3E4)
                              : AppColors.accentOrangeAlt,
                          borderRadius: AppRadius.smRadius,
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: AppRadius.smRadius,
                            onTap: out
                                ? null
                                : () => AppToast.success(
                                      context,
                                      title: 'Added to order',
                                      message:
                                          '$_qty × ${product.name} (mock — Phase 4 cart).',
                                    ),
                            child: Center(
                              child: out
                                  ? Text(
                                      'Out of Stock',
                                      style: AppTypography.bodySemibold(
                                        color: AppColors.textSecondary,
                                      ),
                                    )
                                  : Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(
                                          Icons.shopping_cart_outlined,
                                          size: 18,
                                          color: AppColors.textOnOrange,
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          'Add to Order',
                                          style: AppTypography.bodySemibold(
                                            color: AppColors.textOnOrange,
                                          ).copyWith(letterSpacing: 0.28),
                                        ),
                                      ],
                                    ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Gallery extends StatelessWidget {
  const _Gallery({
    required this.images,
    required this.page,
    required this.controller,
    required this.onPageChanged,
  });

  final List<String> images;
  final int page;
  final PageController controller;
  final ValueChanged<int> onPageChanged;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.borderDefault)),
      ),
      child: SizedBox(
        height: 320,
        child: Stack(
          children: [
            PageView.builder(
              controller: controller,
              itemCount: images.length,
              onPageChanged: onPageChanged,
              itemBuilder: (context, index) {
                return Image.asset(
                  images[index],
                  fit: BoxFit.cover,
                  width: double.infinity,
                  errorBuilder: (context, error, stackTrace) => const ColoredBox(
                    color: AppColors.surfaceReadonly,
                    child: Center(
                      child: Icon(
                        Icons.inventory_2_outlined,
                        size: 48,
                        color: AppColors.textTertiary,
                      ),
                    ),
                  ),
                );
              },
            ),
            if (images.length > 1)
              Positioned(
                left: 0,
                right: 0,
                bottom: 16,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < images.length; i++) ...[
                      if (i > 0) const SizedBox(width: 8),
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: i == page
                              ? AppColors.brandDark
                              : AppColors.borderDefault,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _IdentityCard extends StatelessWidget {
  const _IdentityCard({required this.product});

  final CatalogProduct product;

  @override
  Widget build(BuildContext context) {
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                product.brandName.toUpperCase(),
                style: AppTypography.caption(color: AppColors.brandDark)
                    .copyWith(
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0.6,
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 4),
                child: Icon(
                  Icons.chevron_right,
                  size: 12,
                  color: AppColors.textTertiary,
                ),
              ),
              Text(
                product.categoryLabel ?? 'Catalog',
                style: AppTypography.caption().copyWith(
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0.48,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            product.name,
            style: AppTypography.h1(color: AppColors.textInk),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Text.rich(
                TextSpan(
                  style: AppTypography.bodyRegular(),
                  children: [
                    const TextSpan(text: 'SKU: '),
                    TextSpan(
                      text: product.sku ?? '—',
                      style: AppTypography.bodySemibold(
                        color: AppColors.textSecondary,
                      ).copyWith(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: CircleAvatar(
                  radius: 2,
                  backgroundColor: AppColors.borderDefault,
                ),
              ),
              Flexible(
                child: Text.rich(
                  TextSpan(
                    style: AppTypography.bodyRegular(),
                    children: [
                      const TextSpan(text: 'Unit: '),
                      TextSpan(
                        text: product.unitDetail ?? product.unit,
                        style: AppTypography.bodySemibold(
                          color: AppColors.textSecondary,
                        ).copyWith(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PricingCard extends StatelessWidget {
  const _PricingCard({required this.product});

  final CatalogProduct product;

  @override
  Widget build(BuildContext context) {
    final inStock = product.inStock;
    return _Card(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      product.priceLabel,
                      style: AppTypography.h4(color: AppColors.brandDark)
                          .copyWith(
                        fontSize: 20,
                        height: 24 / 20,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.2,
                      ),
                    ),
                    if (product.originalPriceLabel != null) ...[
                      const SizedBox(width: 8),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text(
                          product.originalPriceLabel!,
                          style: AppTypography.bodyRegular(
                            color: AppColors.textTertiary,
                          ).copyWith(decoration: TextDecoration.lineThrough),
                        ),
                      ),
                    ],
                  ],
                ),
                if (product.bulkDiscountNote != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    product.bulkDiscountNote!,
                    style: AppTypography.caption(
                      color: AppColors.warningText,
                    ).copyWith(
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0.48,
                    ),
                  ),
                ],
              ],
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              color: inStock
                  ? const Color(0x33ABEFE6)
                  : AppColors.disabledBg,
              borderRadius: AppRadius.pillRadius,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    inStock ? Icons.check_circle : Icons.cancel_outlined,
                    size: 14,
                    color: inStock
                        ? AppColors.brandDark
                        : AppColors.textSecondary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    inStock ? 'In Stock' : 'Out of Stock',
                    style: AppTypography.caption(
                      color: inStock
                          ? AppColors.brandDark
                          : AppColors.textSecondary,
                    ).copyWith(
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0.48,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DescriptionCard extends StatelessWidget {
  const _DescriptionCard({required this.product});

  final CatalogProduct product;

  @override
  Widget build(BuildContext context) {
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Product Description',
            style: AppTypography.h4(color: AppColors.textInk),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            product.description ?? 'No description available.',
            style: AppTypography.bodyRegular().copyWith(height: 22.75 / 14),
          ),
          if (product.shelfLife != null ||
              product.storage != null ||
              product.origin != null) ...[
            const SizedBox(height: AppSpacing.lg),
            const Divider(height: 1, color: Color(0xFFE0E3E4)),
            const SizedBox(height: 17),
            Row(
              children: [
                if (product.shelfLife != null)
                  Expanded(
                    child: _Spec(label: 'Shelf Life', value: product.shelfLife!),
                  ),
                if (product.storage != null)
                  Expanded(
                    child: _Spec(label: 'Storage', value: product.storage!),
                  ),
              ],
            ),
            if (product.origin != null) ...[
              const SizedBox(height: 12),
              _Spec(label: 'Origin', value: product.origin!),
            ],
          ],
        ],
      ),
    );
  }
}

class _Spec extends StatelessWidget {
  const _Spec({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.caption(color: AppColors.textTertiary)
              .copyWith(fontWeight: FontWeight.w500, letterSpacing: 0.48),
        ),
        Text(value, style: AppTypography.bodyRegular(color: AppColors.textInk)),
      ],
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderDefault),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D000000),
            offset: Offset(0, 1),
            blurRadius: 1,
          ),
        ],
      ),
      child: Padding(padding: const EdgeInsets.all(17), child: child),
    );
  }
}
