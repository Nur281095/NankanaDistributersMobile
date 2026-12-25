import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/app_routes.dart';
import '../../core/network/api_exception.dart';
import '../../core/network/api_response.dart';
import '../../core/network/error_presenter.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/media/app_image.dart';
import '../../core/widgets/navigation/app_top_bar.dart';
import 'data/catalog_providers.dart';
import 'models/catalog_models.dart';

class OfferDetailScreen extends ConsumerStatefulWidget {
  const OfferDetailScreen({super.key, required this.offerId});

  final int offerId;

  @override
  ConsumerState<OfferDetailScreen> createState() => _OfferDetailScreenState();
}

class _OfferDetailScreenState extends ConsumerState<OfferDetailScreen> {
  late Future<(CatalogOffer, PaginatedData<CatalogProduct>)> _offer;

  @override
  void initState() {
    super.initState();
    _offer = _load();
  }

  Future<(CatalogOffer, PaginatedData<CatalogProduct>)> _load() async {
    if (widget.offerId <= 0) throw const NotFoundException();
    final catalog = ref.read(catalogApiProvider);
    final offer = await catalog.fetchOffer(widget.offerId);
    final products = await catalog.fetchOfferProducts(widget.offerId);
    return (offer, products);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppBackTopBar(title: 'Offer'),
      backgroundColor: AppPalette.of(context).pageBackgroundCool,
      body: FutureBuilder(
        future: _offer,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            final expired = snapshot.error is NotFoundException;
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      expired
                          ? 'This offer is no longer available.'
                          : presentApiError(snapshot.error!),
                      textAlign: TextAlign.center,
                    ),
                    if (!expired)
                      TextButton(
                        onPressed: () => setState(() => _offer = _load()),
                        child: const Text('Try again'),
                      ),
                  ],
                ),
              ),
            );
          }

          final (offer, products) = snapshot.requireData;
          return _OfferProducts(
            key: ValueKey(_offer),
            offerId: widget.offerId,
            offer: offer,
            firstPage: products,
            onRefresh: () async {
              setState(() => _offer = _load());
              try {
                await _offer;
              } catch (_) {
                /* Displayed by FutureBuilder. */
              }
            },
          );
        },
      ),
    );
  }
}

class _OfferProducts extends ConsumerStatefulWidget {
  const _OfferProducts({
    super.key,
    required this.offerId,
    required this.offer,
    required this.firstPage,
    required this.onRefresh,
  });

  final int offerId;
  final CatalogOffer offer;
  final PaginatedData<CatalogProduct> firstPage;
  final Future<void> Function() onRefresh;

  @override
  ConsumerState<_OfferProducts> createState() => _OfferProductsState();
}

class _OfferProductsState extends ConsumerState<_OfferProducts> {
  late final _products = [...widget.firstPage.items];
  late var _page = widget.firstPage;
  bool _loadingMore = false;
  String? _error;

  Future<void> _loadMore() async {
    setState(() {
      _loadingMore = true;
      _error = null;
    });
    try {
      final next = await ref
          .read(catalogApiProvider)
          .fetchOfferProducts(widget.offerId, page: _page.meta.currentPage + 1);
      if (!mounted) return;
      setState(() {
        _page = next;
        _products.addAll(next.items);
      });
    } catch (error) {
      if (mounted) setState(() => _error = presentApiError(error));
    } finally {
      if (mounted) setState(() => _loadingMore = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final offer = widget.offer;
    return RefreshIndicator(
      onRefresh: widget.onRefresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          if (offer.imageUrl.isNotEmpty)
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(height: 180, child: AppImage(offer.imageUrl)),
            ),
          const SizedBox(height: AppSpacing.md),
          Text(
            offer.title,
            style: AppTypography.h3(color: AppPalette.of(context).brandDark),
          ),
          if (offer.description.trim().isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              offer.description,
              style: AppTypography.bodyRegular(
                color: AppPalette.of(context).textSecondary,
              ),
            ),
          ],
          if (offer.endDate case final DateTime date) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Available through ${MaterialLocalizations.of(context).formatMediumDate(date)}',
              style: AppTypography.caption(
                color: AppPalette.of(context).textSecondary,
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          Text(
            'Eligible products',
            style: AppTypography.h4(color: AppPalette.of(context).textPrimary),
          ),
          if (_products.isEmpty)
            const Text('No products are currently listed for this offer.'),
          for (final product in _products)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: SizedBox.square(
                dimension: 48,
                child: AppImage(product.imageAsset, fit: BoxFit.contain),
              ),
              title: Text(product.name),
              subtitle: Text(product.priceLabel),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(
                context,
              ).pushNamed(AppRoutes.productDetail, arguments: product.id),
            ),
          if (_error != null) Text(_error!, textAlign: TextAlign.center),
          if (_page.hasMorePages)
            TextButton(
              onPressed: _loadingMore ? null : _loadMore,
              child: Text(_loadingMore ? 'Loading…' : 'Load more products'),
            ),
        ],
      ),
    );
  }
}
