import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';
import '../../../core/widgets/media/app_image.dart';
import '../models/home_models.dart';

/// Home product tile: full-bleed image with a dark overlay for title, price,
/// and quantity controls. Sized so two columns fit the home rail viewport.
class HomeProductCard extends StatelessWidget {
  const HomeProductCard({
    super.key,
    required this.product,
    this.width,
    this.quantity = 0,
    this.onTap,
    this.onIncrement,
    this.onDecrement,
    this.onLockedTap,
  });

  final HomeProduct product;
  final double? width;
  final int quantity;
  final VoidCallback? onTap;
  final FutureOr<void> Function()? onIncrement;
  final FutureOr<void> Function()? onDecrement;
  final VoidCallback? onLockedTap;

  static const double _pad = 8;
  static const double stepperHeight = 28;
  static const BorderRadius _radius = AppRadius.smRadius;

  /// Portrait overlay card so a 2×2 grid stays compact on a phone.
  static const double overlayAspectRatio = 0.86;

  /// Two columns fill the screen (padding + one gutter).
  static double widthForRail(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    const horizontalPad = AppSpacing.lg * 2;
    const gap = AppSpacing.md;
    return (screenWidth - horizontalPad - gap) / 2;
  }

  static double heightFor(double cardWidth) => cardWidth / overlayAspectRatio;

  @override
  Widget build(BuildContext context) {
    final cardWidth = width ?? widthForRail(context);
    final cardHeight = heightFor(cardWidth);

    return SizedBox(
      width: cardWidth,
      height: cardHeight,
      child: Material(
        color: AppPalette.of(context).surfaceReadonly,
        borderRadius: _radius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: _radius,
          child: Ink(
            decoration: BoxDecoration(
              borderRadius: _radius,
              border: Border.all(color: AppPalette.of(context).borderCard),
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                AppImage(
                  product.imageAsset,
                  fit: BoxFit.cover,
                  placeholder: ColoredBox(
                    color: AppPalette.of(context).surfaceReadonly,
                    child: Center(
                      child: Icon(
                        Icons.inventory_2_outlined,
                        color: AppPalette.of(context).textTertiary,
                      ),
                    ),
                  ),
                ),
                const ColoredBox(color: Color(0x26000000)),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0x00000000), Color(0xB3000000)],
                      stops: [0.4, 1.0],
                    ),
                  ),
                ),
                if (!product.inStock)
                  const ColoredBox(color: Color(0x66000000)),
                Padding(
                  padding: const EdgeInsets.all(_pad),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _BadgeRow(product: product),
                      const Spacer(),
                      _OverlayDetails(
                        product: product,
                        quantity: quantity,
                        onIncrement: onIncrement,
                        onDecrement: onDecrement,
                        onLockedTap: onLockedTap,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BadgeRow extends StatelessWidget {
  const _BadgeRow({required this.product});

  final HomeProduct product;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (product.discountLabel != null)
          _Pill(
            label: product.discountLabel!,
            background: AppColors.accentOrangeAlt,
            foreground: AppColors.textOnOrange,
          ),
        if (!product.inStock) ...[
          if (product.discountLabel != null) const SizedBox(width: 4),
          _Pill(
            label: 'OUT OF STOCK',
            background: Color(0xE6D7DADB),
            foreground: AppColors.textSecondary,
          ),
        ],
        const Spacer(),
        if (product.unit.isNotEmpty)
          Flexible(
            child: Align(
              alignment: Alignment.centerRight,
              child: _Pill(
                label: product.unit,
                background: const Color(0xCCFFFFFF),
                foreground: AppColors.textInk,
              ),
            ),
          ),
      ],
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({
    required this.label,
    required this.background,
    required this.foreground,
  });

  final String label;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.caption(
            color: foreground,
          ).copyWith(fontWeight: FontWeight.w600, fontSize: 10, height: 1.2),
        ),
      ),
    );
  }
}

class _OverlayDetails extends StatelessWidget {
  const _OverlayDetails({
    required this.product,
    required this.quantity,
    this.onIncrement,
    this.onDecrement,
    this.onLockedTap,
  });

  final HomeProduct product;
  final int quantity;
  final FutureOr<void> Function()? onIncrement;
  final FutureOr<void> Function()? onDecrement;
  final VoidCallback? onLockedTap;

  @override
  Widget build(BuildContext context) {
    final onSale = product.originalPriceLabel != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (product.brand.isNotEmpty)
          Text(
            product.brand.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style:
                AppTypography.caption(
                  color: Colors.white.withValues(alpha: 0.8),
                ).copyWith(
                  fontSize: 10,
                  letterSpacing: 0.4,
                  fontWeight: FontWeight.w600,
                  height: 1.2,
                ),
          ),
        Text(
          product.name,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.bodySemibold(
            color: Colors.white,
          ).copyWith(fontSize: 13, height: 16 / 13),
        ),
        const SizedBox(height: 6),
        if (product.locked)
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: product.msrpLabel == null
                    ? const SizedBox.shrink()
                    : Text.rich(
                        TextSpan(
                          style: AppTypography.caption(
                            color: Colors.white.withValues(alpha: 0.8),
                          ),
                          children: [
                            const TextSpan(text: 'Est. Retail '),
                            TextSpan(
                              text: product.msrpLabel,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
              ),
              const SizedBox(width: 8),
              _RoundIconButton(
                icon: Icons.lock_outline,
                onTap: onLockedTap,
                background: Colors.white.withValues(alpha: 0.92),
                foreground: AppColors.brandDark,
              ),
            ],
          )
        else
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      product.priceLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style:
                          AppTypography.bodySemibold(
                            color: onSale
                                ? AppColors.accentOrangeAlt
                                : Colors.white,
                          ).copyWith(
                            fontSize: 15,
                            height: 18 / 15,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.2,
                          ),
                    ),
                    if (product.originalPriceLabel != null)
                      Text(
                        product.originalPriceLabel!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style:
                            AppTypography.caption(
                              color: Colors.white.withValues(alpha: 0.65),
                            ).copyWith(
                              decoration: TextDecoration.lineThrough,
                              decorationColor: Colors.white.withValues(
                                alpha: 0.65,
                              ),
                            ),
                      ),
                    if (!product.inStock)
                      Text(
                        'Out of stock',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.caption(
                          color: Colors.white.withValues(alpha: 0.85),
                        ).copyWith(fontWeight: FontWeight.w600),
                      ),
                  ],
                ),
              ),
              if (product.inStock) ...[
                const SizedBox(width: 8),
                _OverlayCartControl(
                  quantity: quantity,
                  onIncrement: onIncrement,
                  onDecrement: quantity > 0 ? onDecrement : null,
                ),
              ],
            ],
          ),
      ],
    );
  }
}

/// Compact overlay cart control. Empty state is a brand + circle; once the
/// product is in cart it expands into a glass pill with − qty +.
class _OverlayCartControl extends StatefulWidget {
  const _OverlayCartControl({
    required this.quantity,
    this.onIncrement,
    this.onDecrement,
  });

  final int quantity;
  final FutureOr<void> Function()? onIncrement;
  final FutureOr<void> Function()? onDecrement;

  @override
  State<_OverlayCartControl> createState() => _OverlayCartControlState();
}

class _OverlayCartControlState extends State<_OverlayCartControl> {
  bool _busy = false;

  Future<void> _run(FutureOr<void> Function()? action) async {
    if (action == null || _busy) return;
    setState(() => _busy = true);
    try {
      await action();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.quantity <= 0) {
      return _RoundIconButton(
        icon: Icons.add,
        onTap: _busy ? null : () => _run(widget.onIncrement),
        background: AppColors.brandPrimary,
        foreground: Colors.white,
        busy: _busy,
      );
    }

    return GestureDetector(
      onTap: () {},
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppPalette.of(context).surface.withValues(alpha: 0.94),
          borderRadius: BorderRadius.circular(HomeProductCard.stepperHeight),
        ),
        child: SizedBox(
          height: HomeProductCard.stepperHeight,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _RoundIconButton(
                icon: Icons.remove,
                onTap: _busy ? null : () => _run(widget.onDecrement),
                background: Colors.transparent,
                foreground: AppPalette.of(context).brandDark,
              ),
              SizedBox(
                width: 22,
                child: Center(
                  child: _busy
                      ? SizedBox(
                          width: 12,
                          height: 12,
                          child: CircularProgressIndicator(
                            strokeWidth: 1.6,
                            color: AppPalette.of(context).brandDark,
                          ),
                        )
                      : Text(
                          '${widget.quantity}',
                          style: AppTypography.bodySemibold(
                            color: AppPalette.of(context).brandDark,
                          ).copyWith(fontSize: 13, height: 1),
                        ),
                ),
              ),
              _RoundIconButton(
                icon: Icons.add,
                onTap: _busy ? null : () => _run(widget.onIncrement),
                background: AppColors.brandPrimary,
                foreground: Colors.white,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  const _RoundIconButton({
    required this.icon,
    required this.background,
    required this.foreground,
    this.onTap,
    this.busy = false,
  });

  final IconData icon;
  final Color background;
  final Color foreground;
  final VoidCallback? onTap;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: HomeProductCard.stepperHeight,
      height: HomeProductCard.stepperHeight,
      child: Material(
        color: background,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: Center(
            child: busy
                ? SizedBox(
                    width: 12,
                    height: 12,
                    child: CircularProgressIndicator(
                      strokeWidth: 1.6,
                      color: foreground,
                    ),
                  )
                : Icon(icon, size: 16, color: foreground),
          ),
        ),
      ),
    );
  }
}
