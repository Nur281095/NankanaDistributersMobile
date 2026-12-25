import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/app_routes.dart';
import '../../core/network/error_presenter.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/buttons/app_button.dart';
import '../../core/widgets/media/app_image.dart';
import '../../core/widgets/navigation/app_top_bar.dart';
import 'data/catalog_providers.dart';
import 'models/catalog_models.dart';
import 'widgets/brand_grid_card.dart';

/// Company detail + brands grid (Figma `1:1246`).
class CompanyBrandsScreen extends ConsumerStatefulWidget {
  const CompanyBrandsScreen({super.key, required this.companyId});

  final String companyId;

  @override
  ConsumerState<CompanyBrandsScreen> createState() =>
      _CompanyBrandsScreenState();
}

class _CompanyBrandsScreenState extends ConsumerState<CompanyBrandsScreen> {
  bool _loading = true;
  String? _error;
  CatalogCompany? _company;
  final List<CatalogBrand> _brands = [];
  int _page = 1;
  bool _hasMore = true;
  bool _loadingMore = false;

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
      final company = await api.fetchCompany(widget.companyId);
      final brandsPage = await api.fetchCompanyBrands(widget.companyId);
      if (!mounted) return;
      setState(() {
        _company = company;
        _brands
          ..clear()
          ..addAll(brandsPage.items);
        _hasMore = brandsPage.hasMorePages;
        _page = brandsPage.meta.currentPage;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = presentApiError(error);
        _company = null;
        _brands.clear();
      });
    }
  }

  Future<void> _loadMore() async {
    if (_loadingMore || _loading || !_hasMore) return;
    setState(() => _loadingMore = true);
    try {
      final page = await ref
          .read(catalogApiProvider)
          .fetchCompanyBrands(widget.companyId, page: _page + 1);
      if (!mounted) return;
      setState(() {
        _brands.addAll(page.items);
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
        appBar: AppBackTopBar(title: 'Company'),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_error != null || _company == null) {
      return Scaffold(
        appBar: const AppBackTopBar(title: 'Company'),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _error ?? 'Company not found',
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

    final company = _company!;
    final brands = _brands;

    return Scaffold(
      backgroundColor: AppPalette.of(context).pageBackgroundCool,
      appBar: AppBackTopBar(title: company.name.split(' ').first),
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
            DecoratedBox(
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
              child: Padding(
                padding: const EdgeInsets.all(17),
                child: Column(
                  children: [
                    Container(
                      width: 96,
                      height: 96,
                      decoration: BoxDecoration(
                        color: AppPalette.of(context).surfaceReadonly,
                        borderRadius: AppRadius.smRadius,
                        border: Border.all(
                          color: AppPalette.of(context).borderDefault,
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: AppImage(
                        company.logoAsset,
                        fit: BoxFit.cover,
                        width: 96,
                        height: 96,
                        placeholder: Icon(
                          Icons.business,
                          color: AppPalette.of(context).textTertiary,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      company.fullName ?? company.name,
                      textAlign: TextAlign.center,
                      style: AppTypography.h1(
                        color: AppPalette.of(context).textInk,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      company.categoryLabel ?? company.subtitle,
                      textAlign: TextAlign.center,
                      style: AppTypography.bodySemibold(
                        color: AppPalette.of(context).textSecondary,
                      ).copyWith(letterSpacing: 0.28),
                    ),
                    if (company.description != null &&
                        company.description!.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        company.description!,
                        textAlign: TextAlign.center,
                        style: AppTypography.bodyRegular(
                          color: AppPalette.of(context).textSecondary,
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.sm + 8),
                    Wrap(
                      spacing: 4,
                      runSpacing: 8,
                      alignment: WrapAlignment.center,
                      children: [
                        if (company.isOfficialPartner)
                          const _Chip(
                            icon: Icons.verified,
                            label: 'Official Partner',
                            filled: true,
                          ),
                        _Chip(
                          icon: Icons.inventory_2_outlined,
                          label: '${company.productCount} Brands Active',
                          filled: false,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Available Brands',
                    style: AppTypography.h4(
                      color: AppPalette.of(context).textInk,
                    ).copyWith(fontSize: 20, height: 28 / 20),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Flexible(
                  child: Text(
                    'Showing ${brands.length} brands',
                    style: AppTypography.bodyRegular(
                      color: AppPalette.of(context).textSecondary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.right,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            if (brands.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
                child: Text(
                  'No brands for this company',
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
                itemCount: brands.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                  // Slightly shorter cells so image is not overly tall.
                  childAspectRatio: 1.05,
                ),
                itemBuilder: (context, index) {
                  final brand = brands[index];
                  return BrandGridCard(
                    brand: brand,
                    onTap: () => Navigator.of(context).pushNamed(
                      AppRoutes.brandProducts,
                      arguments: {'brandId': brand.id, 'companyId': company.id},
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

class _Chip extends StatelessWidget {
  const _Chip({required this.icon, required this.label, required this.filled});

  final IconData icon;
  final String label;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: filled
            ? AppPalette.of(context).brandPrimary.withValues(alpha: 0.1)
            : AppPalette.of(context).surfaceMuted,
        borderRadius: AppRadius.pillRadius,
        border: Border.all(
          color: filled
              ? AppPalette.of(context).brandPrimary.withValues(alpha: 0.2)
              : AppPalette.of(context).borderDefault,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 14,
              color: filled
                  ? AppPalette.of(context).brandPrimary
                  : AppPalette.of(context).textSecondary,
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: AppTypography.caption(
                color: filled
                    ? AppPalette.of(context).brandPrimary
                    : AppPalette.of(context).textSecondary,
              ).copyWith(fontWeight: FontWeight.w500, letterSpacing: 0.48),
            ),
          ],
        ),
      ),
    );
  }
}
