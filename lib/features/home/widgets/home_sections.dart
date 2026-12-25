import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';
import '../../../core/widgets/media/app_image.dart';
import '../models/home_models.dart';
import 'home_product_card.dart';

/// Full-bleed hero slider with page dots (Figma CMS Section 1).
class HomeSliderSection extends StatefulWidget {
  const HomeSliderSection({
    super.key,
    required this.slides,
    this.autoplay = true,
    this.intervalMs = 4000,
    this.onSlideTap,
  });

  final List<HomeSlide> slides;
  final bool autoplay;
  final int intervalMs;
  final void Function(HomeSlide slide)? onSlideTap;

  @override
  State<HomeSliderSection> createState() => _HomeSliderSectionState();
}

class _HomeSliderSectionState extends State<HomeSliderSection> {
  late final PageController _controller;
  int _index = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _controller = PageController();
    _startAutoplay();
  }

  @override
  void didUpdateWidget(covariant HomeSliderSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.autoplay != widget.autoplay ||
        oldWidget.intervalMs != widget.intervalMs ||
        oldWidget.slides.length != widget.slides.length) {
      _timer?.cancel();
      _startAutoplay();
    }
  }

  void _startAutoplay() {
    _timer?.cancel();

    if (!widget.autoplay || widget.slides.length <= 1) return;
    final ms = widget.intervalMs < 1000 ? 1000 : widget.intervalMs;
    _timer = Timer.periodic(Duration(milliseconds: ms), (_) {
      if (!mounted || !_controller.hasClients) return;
      final next = (_index + 1) % widget.slides.length;
      _controller.animateToPage(
        next,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppPalette.of(context).surfaceReadonly,
      child: SizedBox(
        height: 240,
        width: double.infinity,
        child: Stack(
          alignment: Alignment.bottomCenter,
          children: [
            PageView.builder(
              controller: _controller,
              itemCount: widget.slides.length,
              onPageChanged: (i) {
                setState(() => _index = i);
                _startAutoplay();
              },
              itemBuilder: (context, i) {
                final slide = widget.slides[i];
                return Semantics(
                  label: 'Promotion ${i + 1} of ${widget.slides.length}',
                  button: widget.onSlideTap != null,
                  child: GestureDetector(
                    onTap: widget.onSlideTap == null
                        ? null
                        : () => widget.onSlideTap!(slide),
                    child: AppImage(
                      slide.imageAsset,
                      fit: BoxFit.cover,
                      width: double.infinity,
                      height: double.infinity,
                    ),
                  ),
                );
              },
            ),
            if (widget.slides.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < widget.slides.length; i++) ...[
                      if (i > 0) const SizedBox(width: 6),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: i == _index ? 18 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(4),
                          color: i == _index
                              ? Colors.white
                              : Colors.white.withValues(alpha: 0.45),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x66000000),
                              blurRadius: 2,
                              offset: Offset(0, 1),
                            ),
                          ],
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

class HomeBannerSlide {
  const HomeBannerSlide({required this.imageAsset, this.onTap});

  final String imageAsset;
  final VoidCallback? onTap;
}

/// Short promo strip. Separate from the tall home slider: inset, rounded,
/// and about half the height. Several banners page like a slider.
class HomeBannerSlider extends StatefulWidget {
  const HomeBannerSlider({
    super.key,
    required this.banners,
    this.autoplay = true,
    this.intervalMs = 4000,
  });

  final List<HomeBannerSlide> banners;
  final bool autoplay;
  final int intervalMs;

  /// 20% shorter than the previous 108px strip, and well under the 240px hero.
  static const double height = 120;

  @override
  State<HomeBannerSlider> createState() => _HomeBannerSliderState();
}

class _HomeBannerSliderState extends State<HomeBannerSlider> {
  late final PageController _controller;
  int _index = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _controller = PageController();
    _startAutoplay();
  }

  @override
  void didUpdateWidget(covariant HomeBannerSlider oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.autoplay != widget.autoplay ||
        oldWidget.intervalMs != widget.intervalMs ||
        oldWidget.banners.length != widget.banners.length) {
      _timer?.cancel();
      _startAutoplay();
    }
  }

  void _startAutoplay() {
    _timer?.cancel();
    if (!widget.autoplay || widget.banners.length <= 1) return;
    final ms = widget.intervalMs < 1000 ? 1000 : widget.intervalMs;
    _timer = Timer.periodic(Duration(milliseconds: ms), (_) {
      if (!mounted || !_controller.hasClients) return;
      final next = (_index + 1) % widget.banners.length;
      _controller.animateToPage(
        next,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.banners.isEmpty) return const SizedBox.shrink();

    return Column(
      children: [
        SizedBox(
          height: HomeBannerSlider.height,
          child: PageView.builder(
            controller: _controller,
            itemCount: widget.banners.length,
            onPageChanged: (i) {
              setState(() => _index = i);
              _startAutoplay();
            },
            itemBuilder: (context, i) {
              final banner = widget.banners[i];
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                child: Semantics(
                  label: 'Banner ${i + 1} of ${widget.banners.length}',
                  button: banner.onTap != null,
                  child: GestureDetector(
                    onTap: banner.onTap,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: AppImage(
                        banner.imageAsset,
                        fit: BoxFit.cover,
                        width: double.infinity,
                        height: HomeBannerSlider.height,
                        placeholder: Container(
                          color: AppColors.brandPrimary,
                          alignment: Alignment.center,
                          child: Text(
                            'STOCK UP & SAVE BIG!',
                            style: AppTypography.h4(color: Colors.white),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class HomeProductRail extends StatefulWidget {
  const HomeProductRail({
    super.key,
    required this.products,
    this.quantities = const {},
    this.onIncrement,
    this.onDecrement,
    this.onLockedTap,
    this.onProductTap,
  });

  final List<HomeProduct> products;
  final Map<String, int> quantities;
  final FutureOr<void> Function(HomeProduct product)? onIncrement;
  final FutureOr<void> Function(HomeProduct product)? onDecrement;
  final void Function(HomeProduct product)? onLockedTap;
  final void Function(HomeProduct product)? onProductTap;

  static const int pageSize = 4;
  static const int rows = 2;
  static const double columnGap = AppSpacing.md;
  static const double rowGap = AppSpacing.md;

  /// Two stacked rows, used by the home loading skeleton.
  static double railHeightFor(double cardWidth) {
    return heightForCount(cardWidth, pageSize);
  }

  /// One row when the visible page has 1 or 2 products, two rows for 3 or 4.
  static double heightForCount(double cardWidth, int count) {
    if (count <= 0) return 0;
    final rowCount = count <= 2 ? 1 : rows;
    return (HomeProductCard.heightFor(cardWidth) * rowCount) +
        (rowCount > 1 ? rowGap : 0);
  }

  static List<List<HomeProduct>> pagesOf(List<HomeProduct> products) {
    final pages = <List<HomeProduct>>[];
    for (var i = 0; i < products.length; i += pageSize) {
      final end = i + pageSize > products.length
          ? products.length
          : i + pageSize;
      pages.add(products.sublist(i, end));
    }
    return pages;
  }

  @override
  State<HomeProductRail> createState() => _HomeProductRailState();
}

class _HomeProductRailState extends State<HomeProductRail> {
  late final PageController _controller;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _controller = PageController();
  }

  @override
  void didUpdateWidget(covariant HomeProductRail oldWidget) {
    super.didUpdateWidget(oldWidget);
    final pageCount = HomeProductRail.pagesOf(widget.products).length;
    if (pageCount == 0) {
      _index = 0;
      return;
    }
    if (_index >= pageCount) {
      _index = pageCount - 1;
      if (_controller.hasClients) {
        _controller.jumpToPage(_index);
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pages = HomeProductRail.pagesOf(widget.products);
    if (pages.isEmpty) return const SizedBox.shrink();

    final cardWidth = HomeProductCard.widthForRail(context);
    final pageIndex = _index.clamp(0, pages.length - 1);
    final height = HomeProductRail.heightForCount(
      cardWidth,
      pages[pageIndex].length,
    );

    return Column(
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          height: height,
          child: PageView.builder(
            controller: _controller,
            itemCount: pages.length,
            onPageChanged: (i) => setState(() => _index = i),
            itemBuilder: (context, page) {
              return _ProductPage(
                products: pages[page],
                cardWidth: cardWidth,
                quantities: widget.quantities,
                onIncrement: widget.onIncrement,
                onDecrement: widget.onDecrement,
                onLockedTap: widget.onLockedTap,
                onProductTap: widget.onProductTap,
              );
            },
          ),
        ),
      ],
    );
  }
}

class _ProductPage extends StatelessWidget {
  const _ProductPage({
    required this.products,
    required this.cardWidth,
    required this.quantities,
    required this.onIncrement,
    required this.onDecrement,
    required this.onLockedTap,
    required this.onProductTap,
  });

  final List<HomeProduct> products;
  final double cardWidth;
  final Map<String, int> quantities;
  final FutureOr<void> Function(HomeProduct product)? onIncrement;
  final FutureOr<void> Function(HomeProduct product)? onDecrement;
  final void Function(HomeProduct product)? onLockedTap;
  final void Function(HomeProduct product)? onProductTap;

  @override
  Widget build(BuildContext context) {
    final top = products.take(2).toList();
    final bottom = products.length > 2
        ? products.sublist(2)
        : const <HomeProduct>[];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _ProductRow(
            products: top,
            cardWidth: cardWidth,
            quantities: quantities,
            onIncrement: onIncrement,
            onDecrement: onDecrement,
            onLockedTap: onLockedTap,
            onProductTap: onProductTap,
          ),
          if (bottom.isNotEmpty) ...[
            const SizedBox(height: HomeProductRail.rowGap),
            _ProductRow(
              products: bottom,
              cardWidth: cardWidth,
              quantities: quantities,
              onIncrement: onIncrement,
              onDecrement: onDecrement,
              onLockedTap: onLockedTap,
              onProductTap: onProductTap,
            ),
          ],
        ],
      ),
    );
  }
}

class _ProductRow extends StatelessWidget {
  const _ProductRow({
    required this.products,
    required this.cardWidth,
    required this.quantities,
    required this.onIncrement,
    required this.onDecrement,
    required this.onLockedTap,
    required this.onProductTap,
  });

  final List<HomeProduct> products;
  final double cardWidth;
  final Map<String, int> quantities;
  final FutureOr<void> Function(HomeProduct product)? onIncrement;
  final FutureOr<void> Function(HomeProduct product)? onDecrement;
  final void Function(HomeProduct product)? onLockedTap;
  final void Function(HomeProduct product)? onProductTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < products.length; i++) ...[
          if (i > 0) const SizedBox(width: HomeProductRail.columnGap),
          HomeProductCard(
            product: products[i],
            width: cardWidth,
            quantity: quantities[products[i].id] ?? 0,
            onTap: onProductTap == null
                ? null
                : () => onProductTap!(products[i]),
            onIncrement: onIncrement == null
                ? null
                : () => onIncrement!(products[i]),
            onDecrement: onDecrement == null
                ? null
                : () => onDecrement!(products[i]),
            onLockedTap: onLockedTap == null
                ? null
                : () => onLockedTap!(products[i]),
          ),
        ],
      ],
    );
  }
}
