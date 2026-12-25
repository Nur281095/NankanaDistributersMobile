import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/error_presenter.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/buttons/app_button.dart';
import '../../core/widgets/feedback/app_toast.dart';
import '../../core/widgets/media/app_image.dart';
import '../../core/widgets/media/fullscreen_image_gallery.dart';
import '../../core/widgets/navigation/app_top_bar.dart';
import '../cart/cart_controller.dart';
import '../cart/models/cart_models.dart';
import '../cart/widgets/product_quantity_sheet.dart';
import 'data/catalog_providers.dart';
import 'models/catalog_models.dart';

/// Product detail (Figma `1:1469`).
class ProductDetailScreen extends ConsumerStatefulWidget {
  const ProductDetailScreen({super.key, required this.productId});

  final String productId;

  @override
  ConsumerState<ProductDetailScreen> createState() =>
      _ProductDetailScreenState();
}

class _ProductDetailScreenState extends ConsumerState<ProductDetailScreen> {
  int _page = 0;
  final _pageController = PageController();
  bool _loading = true;
  String? _error;
  CatalogProduct? _product;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final product = await ref
          .read(catalogApiProvider)
          .fetchProduct(widget.productId);
      if (!mounted) return;
      setState(() {
        _product = product;
        _loading = false;
        _page = 0;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = presentApiError(error);
        _product = null;
      });
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        appBar: AppBackTopBar(title: 'Product Details'),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final product = _product;
    if (product == null) {
      return Scaffold(
        appBar: const AppBackTopBar(title: 'Product Details'),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _error ?? 'Product not available',
                  textAlign: TextAlign.center,
                  style: AppTypography.bodyRegular(
                    color: AppPalette.of(context).textSecondary,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                AppButton(label: 'Retry', onPressed: _load),
              ],
            ),
          ),
        ),
      );
    }

    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final out = product.stockState == CatalogStockState.outOfStock;
    final cart = CartScope.of(context);
    final cartQuantity = cart.quantityFor(product.id);

    return Scaffold(
      backgroundColor: AppPalette.of(context).surfaceReadonly,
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
            decoration: BoxDecoration(
              color: AppPalette.of(context).surface,
              border: Border(
                top: BorderSide(color: AppPalette.of(context).borderDefault),
              ),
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
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (product.hasPackOption) ...[
                    Text(
                      '${product.itemsPerCarton} items per '
                      '${product.effectivePackLabel.toLowerCase()}',
                      style: AppTypography.caption(
                        color: AppPalette.of(context).textSecondary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                  ],
                  AppButton(
                    label: out
                        ? 'Out of Stock'
                        : cartQuantity > 0
                        ? 'Edit cart · $cartQuantity pieces'
                        : 'Choose quantity',
                    icon: Icons.shopping_cart_outlined,
                    onPressed: out
                        ? null
                        : () => showProductQuantitySheet(
                            context: context,
                            cart: cart,
                            productId: product.id,
                            name: product.name,
                            unitPrice: product.unitPrice > 0
                                ? product.unitPrice
                                : parsePriceLabel(product.priceLabel),
                            originalUnitPrice:
                                product.originalPriceLabel == null
                                ? null
                                : parsePriceLabel(product.originalPriceLabel!),
                            imageAsset: product.imageAsset,
                            unitLabel: product.unit,
                            sku: product.sku,
                            stockQuantity: product.stockQuantity,
                            itemsPerCarton: product.itemsPerCarton,
                            packLabel: product.packLabel,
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
      decoration: BoxDecoration(
        color: AppPalette.of(context).surface,
        border: Border(
          bottom: BorderSide(color: AppPalette.of(context).borderDefault),
        ),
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
                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => FullscreenImageGallery.open(
                    context,
                    images: images,
                    initialIndex: index,
                  ),
                  child: AppImage(
                    images[index],
                    fit: BoxFit.contain,
                    width: double.infinity,
                    placeholder: ColoredBox(
                      color: AppPalette.of(context).surface,
                      child: Center(
                        child: Icon(
                          Icons.inventory_2_outlined,
                          size: 48,
                          color: AppPalette.of(context).textTertiary,
                        ),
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
                              ? AppPalette.of(context).brandDark
                              : AppPalette.of(context).borderDefault,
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
              Flexible(
                child: Text(
                  product.brandName.toUpperCase(),
                  style: AppTypography.caption(
                    color: AppPalette.of(context).brandDark,
                  ).copyWith(fontWeight: FontWeight.w500, letterSpacing: 0.6),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 4),
                child: Icon(
                  Icons.chevron_right,
                  size: 12,
                  color: AppPalette.of(context).textTertiary,
                ),
              ),
              Flexible(
                child: Text(
                  product.categoryLabel ?? 'Catalog',
                  style: AppTypography.caption(
                    color: AppPalette.of(context).textSecondary,
                  ).copyWith(fontWeight: FontWeight.w500, letterSpacing: 0.48),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            product.name,
            style: AppTypography.h1(color: AppPalette.of(context).textInk),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Text.rich(
                TextSpan(
                  style: AppTypography.bodyRegular(
                    color: AppPalette.of(context).textSecondary,
                  ),
                  children: [
                    const TextSpan(text: 'SKU: '),
                    TextSpan(
                      text: product.sku ?? '—',
                      style: AppTypography.bodySemibold(
                        color: AppPalette.of(context).textSecondary,
                      ).copyWith(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: CircleAvatar(
                  radius: 2,
                  backgroundColor: AppPalette.of(context).borderDefault,
                ),
              ),
              Flexible(
                child: Text.rich(
                  TextSpan(
                    style: AppTypography.bodyRegular(
                      color: AppPalette.of(context).textSecondary,
                    ),
                    children: [
                      const TextSpan(text: 'Unit: '),
                      TextSpan(
                        text: product.unitDetail ?? product.unit,
                        style: AppTypography.bodySemibold(
                          color: AppPalette.of(context).textSecondary,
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
                    Flexible(
                      child: Text(
                        product.priceLabel,
                        style:
                            AppTypography.h4(
                              color: AppPalette.of(context).brandDark,
                            ).copyWith(
                              fontSize: 20,
                              height: 24 / 20,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.2,
                            ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (product.originalPriceLabel != null) ...[
                      const SizedBox(width: 8),
                      Flexible(
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Text(
                            product.originalPriceLabel!,
                            style: AppTypography.bodyRegular(
                              color: AppPalette.of(context).textTertiary,
                            ).copyWith(decoration: TextDecoration.lineThrough),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                if (product.bulkDiscountNote != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    product.bulkDiscountNote!,
                    style:
                        AppTypography.caption(
                          color: AppPalette.of(context).warningText,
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
                  : AppPalette.of(context).disabledBg,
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
                        ? AppPalette.of(context).brandDark
                        : AppPalette.of(context).textSecondary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    inStock ? 'In Stock' : 'Out of Stock',
                    style:
                        AppTypography.caption(
                          color: inStock
                              ? AppPalette.of(context).brandDark
                              : AppPalette.of(context).textSecondary,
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
            style: AppTypography.h4(color: AppPalette.of(context).textInk),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            product.description ?? 'No description available.',
            style: AppTypography.bodyRegular(
              color: AppPalette.of(context).textSecondary,
            ).copyWith(height: 22.75 / 14),
          ),
          if (product.shelfLife != null ||
              product.storage != null ||
              product.origin != null) ...[
            const SizedBox(height: AppSpacing.lg),
            Divider(height: 1, color: AppPalette.of(context).borderDefault),
            const SizedBox(height: 17),
            Row(
              children: [
                if (product.shelfLife != null)
                  Expanded(
                    child: _Spec(
                      label: 'Shelf Life',
                      value: product.shelfLife!,
                    ),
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
          style: AppTypography.caption(
            color: AppPalette.of(context).textTertiary,
          ).copyWith(fontWeight: FontWeight.w500, letterSpacing: 0.48),
        ),
        Text(
          value,
          style: AppTypography.bodyRegular(
            color: AppPalette.of(context).textInk,
          ),
        ),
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
        color: AppPalette.of(context).surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppPalette.of(context).borderDefault),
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
