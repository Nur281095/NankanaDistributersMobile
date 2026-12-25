import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/app_routes.dart';
import '../../core/network/error_presenter.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/buttons/app_button.dart';
import 'data/catalog_providers.dart';
import 'models/catalog_models.dart';
import 'widgets/catalog_loading_skeleton.dart';
import 'widgets/company_row.dart';

/// Catalog tab root — companies list (Figma `1:1147` + skeleton `4:599`).
class CatalogTabScreen extends ConsumerStatefulWidget {
  const CatalogTabScreen({super.key});

  @override
  ConsumerState<CatalogTabScreen> createState() => CatalogTabScreenState();
}

class CatalogTabScreenState extends ConsumerState<CatalogTabScreen> {
  bool _loading = true;
  bool _loadingMore = false;
  String? _error;
  final List<CatalogCompany> _companies = [];
  int _page = 1;
  bool _hasMore = true;

  @override
  void initState() {
    super.initState();
    _loadInitial();
  }

  Future<void> _loadInitial() async {
    setState(() {
      _loading = true;
      _error = null;
      _page = 1;
      _hasMore = true;
    });

    try {
      final page = await ref.read(catalogApiProvider).fetchCompanies(page: 1);
      if (!mounted) return;
      setState(() {
        _companies
          ..clear()
          ..addAll(page.items);
        _hasMore = page.hasMorePages;
        _page = page.meta.currentPage;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = presentApiError(error);
        _companies.clear();
      });
    }
  }

  Future<void> _loadMore() async {
    if (_loadingMore || _loading || !_hasMore || _error != null) return;
    setState(() => _loadingMore = true);

    try {
      final nextPage = _page + 1;
      final page = await ref
          .read(catalogApiProvider)
          .fetchCompanies(page: nextPage);
      if (!mounted) return;
      setState(() {
        _companies.addAll(page.items);
        _hasMore = page.hasMorePages;
        _page = page.meta.currentPage;
        _loadingMore = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loadingMore = false);
    }
  }

  /// Test / preview helper — re-enters loading then reloads.
  void previewLoading() {
    _loadInitial();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const CatalogLoadingSkeleton();

    if (_error != null) {
      return _CatalogErrorState(message: _error!, onRetry: _loadInitial);
    }

    if (_companies.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Text(
            'No suppliers available yet.',
            textAlign: TextAlign.center,
            style: AppTypography.bodyRegular(
              color: AppPalette.of(context).textSecondary,
            ),
          ),
        ),
      );
    }

    return RefreshIndicator(
      color: AppPalette.of(context).brandPrimary,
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
              'Partner Companies',
              style: AppTypography.h4(
                color: AppPalette.of(context).textInk,
              ).copyWith(fontSize: 20, height: 28 / 20),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Browse our certified wholesale distributors.',
              style: AppTypography.bodyRegular(
                color: AppPalette.of(context).textSecondary,
              ),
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
                  SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppPalette.of(context).textTertiary,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Flexible(
                    child: Text(
                      'Loading more suppliers...',
                      style: AppTypography.bodySemibold(
                        color: AppPalette.of(context).textTertiary,
                      ).copyWith(letterSpacing: 0.28),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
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

class _CatalogErrorState extends StatelessWidget {
  const _CatalogErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppTypography.bodyRegular(
                color: AppPalette.of(context).textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            AppButton(label: 'Retry', onPressed: onRetry),
          ],
        ),
      ),
    );
  }
}
