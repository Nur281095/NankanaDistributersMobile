import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/app_routes.dart';
import '../../core/network/error_presenter.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/buttons/app_button.dart';
import '../../core/widgets/feedback/app_toast.dart';
import '../../core/widgets/media/app_image.dart';
import '../../core/widgets/navigation/app_top_bar.dart';
import '../cart/cart_controller.dart';
import '../cart/models/cart_models.dart';
import '../cart/widgets/product_quantity_sheet.dart';
import '../home/widgets/home_product_card.dart';
import 'data/catalog_providers.dart';
import 'models/catalog_models.dart';
import 'widgets/catalog_product_card.dart';

/// Brand products grid (Figma `1:1349`).
class BrandProductsScreen extends ConsumerStatefulWidget {
  const BrandProductsScreen({
    super.key,
    required this.brandId,
    required this.companyId,
  });

  final String brandId;
  final String companyId;

  @override
  ConsumerState<BrandProductsScreen> createState() =>
      _BrandProductsScreenState();
}

class _BrandProductsScreenState extends ConsumerState<BrandProductsScreen> {
  bool _inStockOnly = false;
  bool _loading = true;
  bool _loadingMore = false;
  String? _error;
  CatalogBrand? _brand;
  final List<CatalogProduct> _products = [];
  int _page = 1;
  bool _hasMore = true;

  Future<void> _bump(CatalogProduct product, int delta) async {
    final cart = CartScope.of(context);
    if (delta < 0) {
      await cart.decrementProduct(product.id);
      return;
    }
    await showProductQuantitySheet(
      context: context,
      cart: cart,
      productId: product.id,
      name: product.name,
      unitPrice: product.unitPrice > 0
          ? product.unitPrice
          : parsePriceLabel(product.priceLabel),
      originalUnitPrice: product.originalPriceLabel == null
          ? null
          : parsePriceLabel(product.originalPriceLabel!),
      imageAsset: product.imageAsset,
      unitLabel: product.unit,
      sku: product.sku,
      stockQuantity: product.stockQuantity,
      itemsPerCarton: product.itemsPerCarton,
      packLabel: product.packLabel,
    );
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
      _page = 1;
      _hasMore = true;
    });

    try {
      final api = ref.read(catalogApiProvider);
      final brand = await api.fetchBrand(widget.brandId);
      final products = await api.fetchBrandProducts(widget.brandId);
      if (!mounted) return;
      setState(() {
        _brand = brand;
        _products
          ..clear()
          ..addAll(products.items);
        _hasMore = products.hasMorePages;
        _page = products.meta.currentPage;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = presentApiError(error);
        _brand = null;
        _products.clear();
      });
    }
  }

  Future<void> _loadMore() async {
    if (_loadingMore || _loading || !_hasMore) return;
    setState(() => _loadingMore = true);
    try {
      final page = await ref
          .read(catalogApiProvider)
          .fetchBrandProducts(widget.brandId, page: _page + 1);
      if (!mounted) return;
      setState(() {
        _products.addAll(page.items);
        _hasMore = page.hasMorePages;
        _page = page.meta.currentPage;
        _loadingMore = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loadingMore = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        appBar: AppBackTopBar(title: 'Al Basit Traders'),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_error != null) {
      return Scaffold(
        appBar: const AppBackTopBar(title: 'Al Basit Traders'),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _error!,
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

    final cart = CartScope.of(context);
    final brand = _brand;
    var products = List<CatalogProduct>.from(_products);
    if (_inStockOnly) {
      products = products.where((p) => p.inStock).toList();
    }

    final resolvedCompanyLabel =
        brand?.companyName?.split(' ').first ?? 'Company';
    final brandName = brand?.name ?? 'Products';
    final logo = brand?.logoAsset ?? '';

    return Scaffold(
      backgroundColor: AppPalette.of(context).pageBackgroundCool,
      appBar: AppBackTopBar(
        title: 'Al Basit Traders',
        actions: [
          IconButton(
            icon: const Icon(Icons.search, size: 20),
            onPressed: () => Navigator.of(context).pushNamed(AppRoutes.search),
          ),
        ],
      ),
      body: NotificationListener<ScrollNotification>(
        onNotification: (n) {
          if (n.metrics.pixels >= n.metrics.maxScrollExtent - 80) {
            _loadMore();
          }
          return false;
        },
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.xxl,
          ),
          children: [
            Row(
              children: [
                Flexible(
                  child: Text(
                    resolvedCompanyLabel,
                    style: AppTypography.bodySemibold(
                      color: AppPalette.of(context).textSecondary,
                    ).copyWith(letterSpacing: 0.28),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4),
                  child: Icon(
                    Icons.chevron_right,
                    size: 14,
                    color: AppPalette.of(context).textTertiary,
                  ),
                ),
                Flexible(
                  child: Text(
                    brandName,
                    style: AppTypography.bodySemibold(
                      color: AppPalette.of(context).textInk,
                    ).copyWith(letterSpacing: 0.28),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: AppPalette.of(context).surface,
                    borderRadius: AppRadius.smRadius,
                    border: Border.all(
                      color: AppPalette.of(context).borderDefault,
                    ),
                  ),
                  padding: const EdgeInsets.all(5),
                  child: AppImage(
                    logo,
                    fit: BoxFit.contain,
                    placeholder: Icon(
                      Icons.branding_watermark_outlined,
                      color: AppPalette.of(context).textTertiary,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.lg),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$brandName Products',
                        style: AppTypography.h1(
                          color: AppPalette.of(context).textInk,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        'Showing ${products.length} items',
                        style: AppTypography.bodyRegular(
                          color: AppPalette.of(context).textSecondary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm + 8),
            Row(
              children: [
                Flexible(
                  child: GestureDetector(
                    onTap: () => setState(() => _inStockOnly = !_inStockOnly),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppPalette.of(context).surface,
                        borderRadius: AppRadius.pillRadius,
                        border: Border.all(
                          color: AppPalette.of(context).borderDefault,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(12, 9, 12, 9),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 20,
                              height: 20,
                              decoration: BoxDecoration(
                                color: _inStockOnly
                                    ? AppColors.brandDark
                                    : AppPalette.of(context).surface,
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(
                                  color: _inStockOnly
                                      ? AppPalette.of(context).brandDark
                                      : AppPalette.of(context).borderDefault,
                                ),
                              ),
                              child: _inStockOnly
                                  ? const Icon(
                                      Icons.check,
                                      size: 14,
                                      color: Colors.white,
                                    )
                                  : null,
                            ),
                            const SizedBox(width: 3),
                            Flexible(
                              child: Text(
                                'In stock only',
                                style: AppTypography.bodySemibold(
                                  color: AppPalette.of(context).textInk,
                                ).copyWith(letterSpacing: 0.28),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Flexible(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Flexible(
                        child: Text(
                          'Sort by: Relevance',
                          style: AppTypography.bodySemibold(
                            color: AppPalette.of(context).textSecondary,
                          ).copyWith(letterSpacing: 0.28),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.right,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        Icons.tune,
                        size: 18,
                        color: AppPalette.of(context).textSecondary,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            if (products.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
                child: Text(
                  'No products in this brand',
                  textAlign: TextAlign.center,
                  style: AppTypography.bodyRegular(
                    color: AppPalette.of(context).textSecondary,
                  ),
                ),
              )
            else
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: products.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: AppSpacing.md,
                  mainAxisSpacing: AppSpacing.md,
                  childAspectRatio: HomeProductCard.overlayAspectRatio,
                ),
                itemBuilder: (context, index) {
                  final product = products[index];
                  final qty = cart.quantityFor(product.id);
                  return CatalogProductCard(
                    product: product,
                    quantity: qty,
                    dashboardStyle: true,
                    onTap: () => Navigator.of(
                      context,
                    ).pushNamed(AppRoutes.productDetail, arguments: product.id),
                    onIncrement: product.inStock
                        ? () => _bump(product, 1)
                        : null,
                    onDecrement: product.inStock && qty > 0
                        ? () => _bump(product, -1)
                        : null,
                    onNotifyMe: () => AppToast.warning(
                      context,
                      title: 'Notify me',
                      message:
                          'Stock alerts will be available in a later update.',
                    ),
                  );
                },
              ),
            if (_loadingMore) ...[
              const SizedBox(height: AppSpacing.xl),
              const Center(
                child: SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
