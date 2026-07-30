import 'package:flutter/material.dart';

import '../../app/app_routes.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/feedback/app_toast.dart';
import '../catalog/data/catalog_mock_data.dart';
import '../catalog/models/catalog_models.dart';
import '../catalog/widgets/catalog_product_card.dart';
import 'widgets/search_empty_state.dart';

/// Product search (Figma `1:1565` idle + results, `4:442` empty).
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key, this.initialQuery});

  final String? initialQuery;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late final TextEditingController _controller;
  final FocusNode _focusNode = FocusNode();
  List<String> _recent = List.of(CatalogMockData.recentSearches);
  List<CatalogProduct> _results = const [];
  bool _hasQueried = false;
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
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialQuery ?? '');
    if ((widget.initialQuery ?? '').trim().length >= 2) {
      _runSearch(widget.initialQuery!);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _runSearch(String raw) {
    final q = raw.trim();
    setState(() {
      _hasQueried = q.length >= 2;
      _results = q.length >= 2 ? CatalogMockData.search(q) : const [];
      if (q.length >= 2 && !_recent.contains(q)) {
        _recent = [q, ..._recent].take(6).toList();
      }
    });
  }

  void _clearSearch() {
    _controller.clear();
    setState(() {
      _hasQueried = false;
      _results = const [];
    });
    _focusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final query = _controller.text.trim();
    final showEmpty = _hasQueried && _results.isEmpty;
    final showResults = _hasQueried && _results.isNotEmpty;

    return Scaffold(
      backgroundColor: AppColors.pageBackgroundCool,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 16, 8),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, size: 20),
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      focusNode: _focusNode,
                      style: AppTypography.input(),
                      textInputAction: TextInputAction.search,
                      onChanged: _runSearch,
                      onSubmitted: _runSearch,
                      decoration: InputDecoration(
                        hintText: 'Search products, brands, or SKUs...',
                        hintStyle: AppTypography.input(
                          color: AppColors.textSecondary,
                        ),
                        prefixIcon: const Icon(
                          Icons.search,
                          size: 18,
                          color: AppColors.textTertiary,
                        ),
                        suffixIcon: query.isEmpty
                            ? null
                            : IconButton(
                                icon: const Icon(Icons.close, size: 18),
                                onPressed: _clearSearch,
                              ),
                        filled: true,
                        fillColor: AppColors.surface,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 14,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: AppRadius.smRadius,
                          borderSide: const BorderSide(
                            color: AppColors.brandDark,
                            width: 2,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: AppRadius.smRadius,
                          borderSide: const BorderSide(
                            color: AppColors.borderDefault,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: AppRadius.smRadius,
                          borderSide: const BorderSide(
                            color: AppColors.brandDark,
                            width: 2,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: AppColors.borderDefault),
            Expanded(
              child: showEmpty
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
                          quantities: _quantities,
                          onOpen: (id) => Navigator.of(context).pushNamed(
                            AppRoutes.productDetail,
                            arguments: id,
                          ),
                          onIncrement: (p) => _bump(p.id, 1),
                          onDecrement: (p) => _bump(p.id, -1),
                        )
                      : _IdleContent(
                          recent: _recent,
                          quantities: _quantities,
                          onClearRecent: () => setState(() => _recent = []),
                          onRecentTap: (term) {
                            _controller.text = term;
                            _runSearch(term);
                          },
                          onOpen: (id) => Navigator.of(context).pushNamed(
                            AppRoutes.productDetail,
                            arguments: id,
                          ),
                          onIncrement: (p) => _bump(p.id, 1),
                          onDecrement: (p) => _bump(p.id, -1),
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
    required this.quantities,
    required this.onClearRecent,
    required this.onRecentTap,
    required this.onOpen,
    required this.onIncrement,
    required this.onDecrement,
  });

  final List<String> recent;
  final Map<String, int> quantities;
  final VoidCallback onClearRecent;
  final ValueChanged<String> onRecentTap;
  final ValueChanged<String> onOpen;
  final ValueChanged<CatalogProduct> onIncrement;
  final ValueChanged<CatalogProduct> onDecrement;

  @override
  Widget build(BuildContext context) {
    final suggested = CatalogMockData.suggestedProducts();

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        if (recent.isNotEmpty) ...[
          Row(
            children: [
              Expanded(
                child: Text(
                  'Recent Searches',
                  style: AppTypography.h4(color: AppColors.textInk),
                ),
              ),
              TextButton(
                onPressed: onClearRecent,
                child: Text(
                  'Clear',
                  style: AppTypography.bodySemibold(
                    color: AppColors.brandDark,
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
                  backgroundColor: AppColors.surfaceReadonly,
                  side: const BorderSide(color: AppColors.borderDefault),
                  shape: const StadiumBorder(),
                  onPressed: () => onRecentTap(term),
                  labelStyle: AppTypography.bodySemibold(
                    color: AppColors.textSecondary,
                  ).copyWith(letterSpacing: 0.28),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.xxl),
        ],
        Text(
          'Suggested for You',
          style: AppTypography.h4(color: AppColors.textInk),
        ),
        const SizedBox(height: AppSpacing.lg),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: suggested.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            childAspectRatio: 0.55,
          ),
          itemBuilder: (context, index) {
            final product = suggested[index];
            final qty = quantities[product.id] ?? 0;
            return CatalogProductCard(
              product: product,
              quantity: qty,
              showBrand: false,
              compact: true,
              showUnitSuffix: true,
              onTap: () => onOpen(product.id),
              onIncrement:
                  product.inStock ? () => onIncrement(product) : null,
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
  final ValueChanged<CatalogProduct> onIncrement;
  final ValueChanged<CatalogProduct> onDecrement;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(AppSpacing.lg),
      itemCount: products.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: 0.55,
      ),
      itemBuilder: (context, index) {
        final product = products[index];
        final qty = quantities[product.id] ?? 0;
        return CatalogProductCard(
          product: product,
          quantity: qty,
          compact: true,
          showBrand: false,
          showUnitSuffix: true,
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
