import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/app_routes.dart';
import '../../core/network/error_presenter.dart';
import '../../core/theme/theme.dart';
import '../cart/cart_controller.dart';
import '../cart/models/cart_models.dart';
import '../cart/widgets/product_quantity_sheet.dart';
import '../catalog/data/catalog_providers.dart';
import '../catalog/models/catalog_models.dart';
import '../catalog/widgets/catalog_product_card.dart';
import '../home/widgets/home_product_card.dart';
import 'widgets/search_empty_state.dart';

/// Product search (Figma `1:1565` idle + results, `4:442` empty).
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key, this.initialQuery});

  final String? initialQuery;

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  late final TextEditingController _controller;
  final FocusNode _focusNode = FocusNode();
  List<String> _recent = const [];
  List<CatalogProduct> _results = const [];
  List<CatalogProduct> _suggested = const [];
  bool _hasQueried = false;
  bool _searching = false;
  bool _loadingSuggested = true;
  String? _searchError;
  Timer? _debounce;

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
    _controller = TextEditingController(text: widget.initialQuery ?? '');
    _bootstrap();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
    });
  }

  Future<void> _bootstrap() async {
    final store = ref.read(recentSearchesStoreProvider);
    final recent = await store.load();
    if (!mounted) return;
    setState(() => _recent = recent);

    try {
      final suggested = await ref
          .read(catalogApiProvider)
          .fetchSuggestedProducts(perPage: 10);
      if (!mounted) return;
      setState(() {
        _suggested = suggested.items;
        _loadingSuggested = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _suggested = const [];
        _loadingSuggested = false;
      });
    }

    final initial = (widget.initialQuery ?? '').trim();
    if (initial.length >= 2) {
      await _runSearch(initial, persistRecent: false);
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onQueryChanged(String raw) {
    _debounce?.cancel();
    final q = raw.trim();
    if (q.length < 2) {
      setState(() {
        _hasQueried = false;
        _results = const [];
        _searchError = null;
        _searching = false;
      });
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 350), () {
      _runSearch(q);
    });
  }

  Future<void> _runSearch(String raw, {bool persistRecent = true}) async {
    final q = raw.trim();
    if (q.length < 2) {
      setState(() {
        _hasQueried = false;
        _results = const [];
        _searchError = null;
        _searching = false;
      });
      return;
    }

    setState(() {
      _hasQueried = true;
      _searching = true;
      _searchError = null;
    });

    try {
      final page = await ref
          .read(catalogApiProvider)
          .searchProducts(q, perPage: 30);
      List<String> recent = _recent;
      if (persistRecent) {
        recent = await ref.read(recentSearchesStoreProvider).add(q);
      }
      if (!mounted) return;
      setState(() {
        _results = page.items;
        _recent = recent;
        _searching = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _results = const [];
        _searching = false;
        _searchError = presentApiError(error);
      });
    }
  }

  Future<void> _clearRecent() async {
    await ref.read(recentSearchesStoreProvider).clear();
    if (!mounted) return;
    setState(() => _recent = []);
  }

  void _clearSearch() {
    _debounce?.cancel();
    _controller.clear();
    setState(() {
      _hasQueried = false;
      _results = const [];
      _searchError = null;
      _searching = false;
    });
    _focusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final cart = CartScope.of(context);
    final quantities = {
      for (final item in cart.items) item.productId: item.quantity,
    };
    final query = _controller.text.trim();
    final showEmpty =
        _hasQueried && !_searching && _results.isEmpty && _searchError == null;
    final showResults = _hasQueried && _results.isNotEmpty;
    final showSearchError = _hasQueried && !_searching && _searchError != null;

    return Scaffold(
      backgroundColor: AppPalette.of(context).pageBackgroundCool,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 16, 8),
              child: Row(
                children: [
                  IconButton(
                    iconSize: AppSpacing.backIconSize,
                    icon: const Icon(Icons.arrow_back_rounded),
                    color: AppPalette.of(context).textPrimary,
                    tooltip: MaterialLocalizations.of(
                      context,
                    ).backButtonTooltip,
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      focusNode: _focusNode,
                      style: AppTypography.input(
                        color: AppPalette.of(context).textPrimary,
                      ),
                      textInputAction: TextInputAction.search,
                      onChanged: _onQueryChanged,
                      onSubmitted: (value) => _runSearch(value),
                      decoration: InputDecoration(
                        hintText: 'Search products, brands, or SKUs...',
                        hintStyle: AppTypography.input(
                          color: AppPalette.of(context).textSecondary,
                        ),
                        prefixIcon: Icon(
                          Icons.search,
                          size: 18,
                          color: AppPalette.of(context).textTertiary,
                        ),
                        suffixIcon: query.isEmpty
                            ? null
                            : IconButton(
                                icon: const Icon(Icons.close, size: 18),
                                onPressed: _clearSearch,
                              ),
                        filled: true,
                        fillColor: AppPalette.of(context).surface,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 14,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: AppRadius.smRadius,
                          borderSide: BorderSide(
                            color: AppPalette.of(context).brandDark,
                            width: 2,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: AppRadius.smRadius,
                          borderSide: BorderSide(
                            color: AppPalette.of(context).borderDefault,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: AppRadius.smRadius,
                          borderSide: BorderSide(
                            color: AppPalette.of(context).brandDark,
                            width: 2,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: AppPalette.of(context).borderDefault),
            Expanded(
              child: _searching
                  ? const Center(child: CircularProgressIndicator())
                  : showSearchError
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.xl),
                        child: Text(
                          _searchError!,
                          textAlign: TextAlign.center,
                          style: AppTypography.bodyRegular(
                            color: AppPalette.of(context).textSecondary,
                          ),
                        ),
                      ),
                    )
                  : showEmpty
                  ? SearchEmptyState(
                      query: query,
                      onClear: _clearSearch,
                      onCategoryTap: (cat) {
                        _controller.text = cat;
                        _runSearch(cat);
                      },
                    )
                  : showResults
                  ? _ResultsGrid(
                      products: _results,
                      quantities: quantities,
                      onOpen: (id) => Navigator.of(
                        context,
                      ).pushNamed(AppRoutes.productDetail, arguments: id),
                      onIncrement: (p) => _bump(p, 1),
                      onDecrement: (p) => _bump(p, -1),
                    )
                  : _IdleContent(
                      recent: _recent,
                      suggested: _suggested,
                      loadingSuggested: _loadingSuggested,
                      quantities: quantities,
                      onClearRecent: _clearRecent,
                      onRecentTap: (term) {
                        _controller.text = term;
                        _runSearch(term);
                      },
                      onOpen: (id) => Navigator.of(
                        context,
                      ).pushNamed(AppRoutes.productDetail, arguments: id),
                      onIncrement: (p) => _bump(p, 1),
                      onDecrement: (p) => _bump(p, -1),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _IdleContent extends StatelessWidget {
  const _IdleContent({
    required this.recent,
    required this.suggested,
    required this.loadingSuggested,
    required this.quantities,
    required this.onClearRecent,
    required this.onRecentTap,
    required this.onOpen,
    required this.onIncrement,
    required this.onDecrement,
  });

  final List<String> recent;
  final List<CatalogProduct> suggested;
  final bool loadingSuggested;
  final Map<String, int> quantities;
  final VoidCallback onClearRecent;
  final ValueChanged<String> onRecentTap;
  final ValueChanged<String> onOpen;
  final FutureOr<void> Function(CatalogProduct) onIncrement;
  final FutureOr<void> Function(CatalogProduct) onDecrement;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        if (recent.isNotEmpty) ...[
          Row(
            children: [
              Expanded(
                child: Text(
                  'Recent Searches',
                  style: AppTypography.h4(
                    color: AppPalette.of(context).textInk,
                  ),
                ),
              ),
              TextButton(
                onPressed: onClearRecent,
                child: Text(
                  'Clear',
                  style: AppTypography.bodySemibold(
                    color: AppPalette.of(context).brandDark,
                  ).copyWith(letterSpacing: 0.28),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final term in recent)
                ActionChip(
                  avatar: const Icon(Icons.history, size: 14),
                  label: Text(term),
                  backgroundColor: AppPalette.of(context).surfaceReadonly,
                  side: BorderSide(color: AppPalette.of(context).borderDefault),
                  shape: const StadiumBorder(),
                  onPressed: () => onRecentTap(term),
                  labelStyle: AppTypography.bodySemibold(
                    color: AppPalette.of(context).textSecondary,
                  ).copyWith(letterSpacing: 0.28),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.xxl),
        ],
        Text(
          'Suggested for You',
          style: AppTypography.h4(color: AppPalette.of(context).textInk),
        ),
        const SizedBox(height: AppSpacing.lg),
        if (loadingSuggested)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.xxl),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (suggested.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
            child: Text(
              'No suggested products yet.',
              style: AppTypography.bodyRegular(
                color: AppPalette.of(context).textSecondary,
              ),
            ),
          )
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: suggested.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: AppSpacing.md,
              mainAxisSpacing: AppSpacing.md,
              childAspectRatio: HomeProductCard.overlayAspectRatio,
            ),
            itemBuilder: (context, index) {
              final product = suggested[index];
              final qty = quantities[product.id] ?? 0;
              return CatalogProductCard(
                product: product,
                quantity: qty,
                dashboardStyle: true,
                onTap: () => onOpen(product.id),
                onIncrement: product.inStock
                    ? () => onIncrement(product)
                    : null,
                onDecrement: product.inStock && qty > 0
                    ? () => onDecrement(product)
                    : null,
              );
            },
          ),
      ],
    );
  }
}

class _ResultsGrid extends StatelessWidget {
  const _ResultsGrid({
    required this.products,
    required this.quantities,
    required this.onOpen,
    required this.onIncrement,
    required this.onDecrement,
  });

  final List<CatalogProduct> products;
  final Map<String, int> quantities;
  final ValueChanged<String> onOpen;
  final FutureOr<void> Function(CatalogProduct) onIncrement;
  final FutureOr<void> Function(CatalogProduct) onDecrement;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(AppSpacing.lg),
      itemCount: products.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: AppSpacing.md,
        mainAxisSpacing: AppSpacing.md,
        childAspectRatio: HomeProductCard.overlayAspectRatio,
      ),
      itemBuilder: (context, index) {
        final product = products[index];
        final qty = quantities[product.id] ?? 0;
        return CatalogProductCard(
          product: product,
          quantity: qty,
          dashboardStyle: true,
          onTap: () => onOpen(product.id),
          onIncrement: product.inStock ? () => onIncrement(product) : null,
          onDecrement: product.inStock && qty > 0
              ? () => onDecrement(product)
              : null,
        );
      },
    );
  }
}
