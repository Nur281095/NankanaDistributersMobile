import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';
import '../models/home_models.dart';
import 'home_product_card.dart';

/// Full-bleed hero slider with page dots (Figma CMS Section 1).
class HomeSliderSection extends StatefulWidget {
  const HomeSliderSection({super.key, required this.slides});

  final List<HomeSlide> slides;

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
    if (widget.slides.length > 1) {
      _timer = Timer.periodic(const Duration(seconds: 4), (_) {
        if (!mounted || !_controller.hasClients) return;
        final next = (_index + 1) % widget.slides.length;
        _controller.animateToPage(
          next,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeInOut,
        );
      });
    }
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
      color: AppColors.surfaceReadonly,
      child: SizedBox(
        height: 195,
        width: double.infinity,
        child: Stack(
          alignment: Alignment.bottomCenter,
          children: [
            PageView.builder(
              controller: _controller,
              itemCount: widget.slides.length,
              onPageChanged: (i) => setState(() => _index = i),
              itemBuilder: (context, i) {
                final slide = widget.slides[i];
                return Image.asset(
                  slide.imageAsset,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  errorBuilder: (_, _, _) => const ColoredBox(
                    color: AppColors.surfaceMuted,
                    child: Center(
                      child: Icon(
                        Icons.image_outlined,
                        size: 40,
                        color: AppColors.textTertiary,
                      ),
                    ),
                  ),
                );
              },
            ),
            if (widget.slides.length > 1)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < widget.slides.length; i++) ...[
                      if (i > 0) const SizedBox(width: AppSpacing.sm),
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: i == _index
                              ? AppColors.brandDark
                              : const Color(0xB3E0E3E4),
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

class HomeBannerSection extends StatelessWidget {
  const HomeBannerSection({super.key, required this.imageAsset, this.onTap});

  final String imageAsset;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: GestureDetector(
        onTap: onTap,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: AspectRatio(
            aspectRatio: 358 / 119,
            child: Image.asset(
              imageAsset,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Container(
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
  }
}

class HomeProductRail extends StatelessWidget {
  const HomeProductRail({
    super.key,
    required this.products,
    this.quantities = const {},
    this.onIncrement,
    this.onDecrement,
    this.onLockedTap,
  });

  final List<HomeProduct> products;
  final Map<String, int> quantities;
  final void Function(HomeProduct product)? onIncrement;
  final void Function(HomeProduct product)? onDecrement;
  final void Function(HomeProduct product)? onLockedTap;

  /// Rail height matches [HomeProductCard.heightFor] exactly (+ list bottom pad).
  static double railHeightFor(double cardWidth) {
    return HomeProductCard.heightFor(cardWidth) + AppSpacing.sm;
  }

  @override
  Widget build(BuildContext context) {
    final cardWidth = HomeProductCard.widthForRail(context);
    final height = railHeightFor(cardWidth);

    return SizedBox(
      height: height,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.only(
          left: AppSpacing.lg,
          right: AppSpacing.lg,
          bottom: AppSpacing.sm,
        ),
        itemCount: products.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.lg),
        itemBuilder: (context, i) {
          final product = products[i];
          return HomeProductCard(
            product: product,
            width: cardWidth,
            quantity: quantities[product.id] ?? 0,
            onIncrement:
                onIncrement == null ? null : () => onIncrement!(product),
            onDecrement:
                onDecrement == null ? null : () => onDecrement!(product),
            onLockedTap:
                onLockedTap == null ? null : () => onLockedTap!(product),
          );
        },
      ),
    );
  }
}
