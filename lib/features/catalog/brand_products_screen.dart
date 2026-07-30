import 'package:flutter/material.dart';

import '../../app/app_routes.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/feedback/app_toast.dart';
import '../../core/widgets/navigation/app_top_bar.dart';
import 'data/catalog_mock_data.dart';
import 'widgets/catalog_product_card.dart';

/// Brand products grid (Figma `1:1349`).
class BrandProductsScreen extends StatefulWidget {
  const BrandProductsScreen({
    super.key,
    required this.brandId,
    required this.companyId,
  });

  final String brandId;
  final String companyId;

  @override
  State<BrandProductsScreen> createState() => _BrandProductsScreenState();
}

class _BrandProductsScreenState extends State<BrandProductsScreen> {
  bool _inStockOnly = true;
  final Map<String, int> _quantities = {};

  void _bump(String id, int delta) {
    setState(() {
      final next = (_quantities[id] ?? 0) + delta;
      if (next <= 0) {
        _quantities.remove(id);
      } else {
        _quantities[id] = next.clamp(1, 999);
      }
    });
    if (delta > 0) {
      AppToast.success(
        context,
        title: 'Cart updated',
        message: 'Quantity ${_quantities[id] ?? 0} (mock — Phase 4 cart).',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final company = CatalogMockData.companyById(widget.companyId);
    final brand = CatalogMockData.brandById(widget.brandId);
    var products = CatalogMockData.productsForBrand(widget.brandId);
    if (products.isEmpty) {
      products = CatalogMockData.productsForCompany(widget.companyId);
    }
    if (_inStockOnly) {
      products = products.where((p) => p.inStock).toList();
    }

    final companyName = company?.name.split(' ').first ?? 'Company';
    final brandName = brand?.name ?? 'Products';

    return Scaffold(
      backgroundColor: AppColors.pageBackgroundCool,
      appBar: AppBackTopBar(
        title: 'Nankana Distributors',
        actions: [
          IconButton(
            icon: const Icon(Icons.search, size: 20),
            onPressed: () =>
                Navigator.of(context).pushNamed(AppRoutes.search),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.xxl,
        ),
        children: [
          Row(
            children: [
              Text(
                companyName,
                style: AppTypography.bodySemibold(
                  color: AppColors.textSecondary,
                ).copyWith(letterSpacing: 0.28),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 4),
                child: Icon(
                  Icons.chevron_right,
                  size: 14,
                  color: AppColors.textTertiary,
                ),
              ),
              Text(
                brandName,
                style: AppTypography.bodySemibold(
                  color: AppColors.textInk,
                ).copyWith(letterSpacing: 0.28),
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
                  color: AppColors.surface,
                  borderRadius: AppRadius.smRadius,
                  border: Border.all(color: AppColors.borderDefault),
                ),
                padding: const EdgeInsets.all(5),
                child: Image.asset(
                  brand?.logoAsset ??
                      company?.logoAsset ??
                      'assets/images/catalog/company_unilever.png',
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) => const Icon(
                    Icons.branding_watermark_outlined,
                    color: AppColors.textTertiary,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$companyName Products',
                      style: AppTypography.h1(color: AppColors.textInk),
                    ),
                    Text(
                      'Showing ${products.length} items',
                      style: AppTypography.bodyRegular(),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm + 8),
          Row(
            children: [
              GestureDetector(
                onTap: () => setState(() => _inStockOnly = !_inStockOnly),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: AppRadius.pillRadius,
                    border: Border.all(color: AppColors.borderDefault),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 9, 17, 9),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 20,
                          height: 20,
                          decoration: BoxDecoration(
                            color: _inStockOnly
                                ? AppColors.brandDark
                                : AppColors.surface,
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(
                              color: _inStockOnly
                                  ? AppColors.brandDark
                                  : AppColors.borderDefault,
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
                        Text(
                          'In stock only',
                          style: AppTypography.bodySemibold(
                            color: AppColors.textInk,
                          ).copyWith(letterSpacing: 0.28),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const Spacer(),
              Text(
                'Sort by: Relevance',
                style: AppTypography.bodySemibold(
                  color: AppColors.textSecondary,
                ).copyWith(letterSpacing: 0.28),
              ),
              const SizedBox(width: 4),
              const Icon(
                Icons.tune,
                size: 18,
                color: AppColors.textSecondary,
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
                style: AppTypography.bodyRegular(),
              ),
            )
          else
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: products.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 0.52,
              ),
              itemBuilder: (context, index) {
                final product = products[index];
                final qty = _quantities[product.id] ?? 0;
                return CatalogProductCard(
                  product: product,
                  quantity: qty,
                  onTap: () => Navigator.of(context).pushNamed(
                    AppRoutes.productDetail,
                    arguments: product.id,
                  ),
                  onIncrement: product.inStock
                      ? () => _bump(product.id, 1)
                      : null,
                  onDecrement: product.inStock && qty > 0
                      ? () => _bump(product.id, -1)
                      : null,
                  onNotifyMe: () => AppToast.warning(
                    context,
                    title: 'Notify me',
                    message: 'We’ll alert you when stock returns (mock).',
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}
