import 'package:flutter/material.dart';

import '../../app/app_routes.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/feedback/app_toast.dart';
import 'data/catalog_mock_data.dart';
import 'models/catalog_models.dart';
import 'widgets/catalog_loading_skeleton.dart';
import 'widgets/company_row.dart';

/// Catalog tab root — companies list (Figma `1:1147` + skeleton `4:599`).
class CatalogTabScreen extends StatefulWidget {
  const CatalogTabScreen({super.key});

  @override
  State<CatalogTabScreen> createState() => CatalogTabScreenState();
}

class CatalogTabScreenState extends State<CatalogTabScreen> {
  bool _loading = true;
  bool _loadingMore = false;
  final List<CatalogCompany> _companies = [];

  @override
  void initState() {
    super.initState();
    _loadInitial();
  }

  Future<void> _loadInitial() async {
    setState(() => _loading = true);
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    setState(() {
      _companies
        ..clear()
        ..addAll(CatalogMockData.companies);
      _loading = false;
    });
  }

  Future<void> _loadMore() async {
    if (_loadingMore || _loading) return;
    setState(() => _loadingMore = true);
    await Future<void>.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;
    setState(() => _loadingMore = false);
    AppToast.success(
      context,
      title: 'End of list',
      message: 'All suppliers loaded (mock).',
    );
  }

  void previewLoading() {
    setState(() {
      _loading = true;
      _companies.clear();
    });
    Future<void>.delayed(const Duration(milliseconds: 900), () {
      if (!mounted) return;
      setState(() {
        _companies.addAll(CatalogMockData.companies);
        _loading = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const CatalogLoadingSkeleton();

    return RefreshIndicator(
      color: AppColors.brandPrimary,
      onRefresh: _loadInitial,
      child: NotificationListener<ScrollNotification>(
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
            Text(
              'Partner Brands',
              style: AppTypography.h4(color: AppColors.textInk).copyWith(
                fontSize: 20,
                height: 28 / 20,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Browse our certified wholesale distributors.',
              style: AppTypography.bodyRegular(),
            ),
            const SizedBox(height: AppSpacing.xl),
            for (var i = 0; i < _companies.length; i++) ...[
              if (i > 0) const SizedBox(height: AppSpacing.lg),
              CompanyRow(
                company: _companies[i],
                onTap: () => Navigator.of(context).pushNamed(
                  AppRoutes.companyBrands,
                  arguments: _companies[i].id,
                ),
              ),
            ],
            if (_loadingMore) ...[
              const SizedBox(height: AppSpacing.xl),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.textTertiary,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    'Loading more suppliers...',
                    style: AppTypography.bodySemibold(
                      color: AppColors.textTertiary,
                    ).copyWith(letterSpacing: 0.28),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
