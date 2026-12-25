import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';
import '../../../core/widgets/media/app_image.dart';
import '../../../core/widgets/product/quantity_stepper.dart';
import '../models/cart_models.dart';

/// Cart line item card — Figma filled (`1:1665`) + stock-error variants.
class CartLineItemCard extends StatelessWidget {
  const CartLineItemCard({
    super.key,
    required this.line,
    required this.onIncrement,
    required this.onDecrement,
    required this.onRemove,
    this.compact = true,
  });

  final CartLine line;
  final FutureOr<void> Function()? onIncrement;
  final FutureOr<void> Function()? onDecrement;
  final VoidCallback onRemove;

  /// Filled-cart compact layout (80px image). Stock-errors uses false (96px).
  final bool compact;

  static const double _stepperWidth = 118;

  @override
  Widget build(BuildContext context) {
    final unavailable = line.isUnavailable;
    final limited = line.status == CartLineStatus.limitedStock;
    final imageSize = compact ? 80.0 : 96.0;
    final showDecimals = !compact;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: unavailable
            ? AppPalette.of(context).errorBannerBg
            : (compact
                  ? AppPalette.of(context).surface
                  : AppPalette.of(context).pageBackgroundCool),
        borderRadius: BorderRadius.circular(compact ? 8 : 12),
        border: Border(
          left: unavailable
              ? BorderSide(color: AppPalette.of(context).danger, width: 4)
              : BorderSide.none,
          top: BorderSide(
            color: limited
                ? AppPalette.of(context).danger
                : AppPalette.of(context).borderDefault,
          ),
          right: BorderSide(
            color: limited
                ? AppPalette.of(context).danger
                : AppPalette.of(context).borderDefault,
          ),
          bottom: BorderSide(
            color: limited
                ? AppPalette.of(context).danger
                : AppPalette.of(context).borderDefault,
          ),
        ),
        boxShadow: AppShadows.soft,
      ),
      padding: EdgeInsets.all(compact ? AppSpacing.lg + 1 : AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _ProductThumb(
                asset: line.imageAsset,
                size: imageSize,
                desaturated: unavailable,
              ),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            line.name,
                            style:
                                (compact
                                        ? AppTypography.bodySemibold(
                                            color: unavailable
                                                ? AppPalette.of(
                                                    context,
                                                  ).textSecondary
                                                : AppPalette.of(
                                                    context,
                                                  ).textInk,
                                          )
                                        : AppTypography.h4(
                                            color: unavailable
                                                ? AppPalette.of(
                                                    context,
                                                  ).textSecondary
                                                : AppPalette.of(
                                                    context,
                                                  ).textInk,
                                          ))
                                    .copyWith(
                                      decoration: unavailable
                                          ? TextDecoration.lineThrough
                                          : null,
                                      letterSpacing: compact ? 0.28 : null,
                                    ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(
                            minWidth: 36,
                            minHeight: 36,
                          ),
                          onPressed: onRemove,
                          icon: Icon(
                            Icons.delete_outline,
                            size: 20,
                            color: AppPalette.of(context).danger,
                          ),
                        ),
                      ],
                    ),
                    if (line.sku != null && !compact) ...[
                      Text(
                        'SKU: ${line.sku}',
                        style: AppTypography.bodyRegular(
                          color: AppPalette.of(context).textSecondary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    if (line.originalUnitPrice != null &&
                        line.originalUnitPrice! > line.unitPrice)
                      Text(
                        'Was ${formatRs(line.originalUnitPrice!)} · Save ${formatRs((line.originalUnitPrice! - line.unitPrice) * line.quantity)}',
                        style: AppTypography.caption(
                          color: AppPalette.of(context).success,
                        ),
                      ),
                    if (compact) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        '${formatRs(line.unitPrice)} / ${line.unitLabel}',
                        style: AppTypography.bodyRegular(
                          color: AppPalette.of(context).textSecondary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ] else ...[
                      const SizedBox(height: AppSpacing.xs),
                      Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: formatRs(
                                line.unitPrice,
                                withDecimals: showDecimals,
                              ),
                              style:
                                  AppTypography.bodySemibold(
                                    color: unavailable
                                        ? AppPalette.of(context).textSecondary
                                        : AppPalette.of(context).textInk,
                                  ).copyWith(
                                    fontSize: 20,
                                    height: 24 / 20,
                                    fontWeight: FontWeight.w700,
                                    decoration: unavailable
                                        ? TextDecoration.lineThrough
                                        : null,
                                  ),
                            ),
                            TextSpan(
                              text: ' / ${line.unitLabel}',
                              style: AppTypography.bodyRegular(
                                color: AppPalette.of(context).textSecondary,
                              ),
                            ),
                          ],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    if (line.hasPackOption) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        '${line.itemsPerCarton} pieces per '
                        '${line.effectivePackLabel.toLowerCase()}'
                        '${_packingBreakdown(line)}',
                        style: AppTypography.caption(
                          color: AppPalette.of(context).brandDark,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: [
                        SizedBox(
                          width: _stepperWidth,
                          child: Opacity(
                            opacity: unavailable ? 0.5 : 1,
                            child: QuantityStepper(
                              quantity: line.quantity,
                              onDecrement: unavailable ? null : onDecrement,
                              onIncrement: unavailable ? null : onIncrement,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            formatRs(
                              line.lineTotal,
                              withDecimals: showDecimals,
                            ),
                            textAlign: TextAlign.right,
                            style:
                                AppTypography.bodySemibold(
                                  color: unavailable
                                      ? AppPalette.of(context).textSecondary
                                      : AppPalette.of(context).brandDark,
                                ).copyWith(
                                  fontSize: compact ? 20 : 18,
                                  height: 24 / (compact ? 20 : 18),
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: -0.2,
                                  decoration: unavailable
                                      ? TextDecoration.lineThrough
                                      : null,
                                ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (unavailable) ...[
            const SizedBox(height: AppSpacing.sm),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.xs,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFFD7DADB),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.block,
                    size: 14,
                    color: AppPalette.of(context).textSecondary,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Flexible(
                    child: Text(
                      'Product no longer available',
                      style: AppTypography.caption(
                        color: AppPalette.of(context).textSecondary,
                      ).copyWith(fontWeight: FontWeight.w500),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (line.isNotAdded) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Not added to your cart yet. Pull down to retry, or remove it.',
              style: AppTypography.caption(
                color: AppPalette.of(context).danger,
              ).copyWith(fontWeight: FontWeight.w500),
            ),
          ],
          if (limited && line.availableStock != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.info_outline,
                  size: 16,
                  color: AppPalette.of(context).danger,
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    'Only ${line.availableStock} units of '
                    '${_shortName(line.name)} are available.',
                    style: AppTypography.caption(
                      color: AppPalette.of(context).danger,
                    ).copyWith(fontWeight: FontWeight.w500),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  static String _shortName(String name) {
    final dash = name.indexOf(' -');
    if (dash > 0) return name.substring(0, dash).trim();
    final comma = name.indexOf(',');
    if (comma > 0) return name.substring(0, comma).trim();
    return name;
  }

  static String _packingBreakdown(CartLine line) {
    final size = line.itemsPerCarton;
    if (size == null || size < 2 || line.quantity < size) return '';

    final packs = line.quantity ~/ size;
    final loosePieces = line.quantity % size;
    final label = line.effectivePackLabel.toLowerCase();
    final packText = '$packs $label${packs == 1 ? '' : 's'}';
    if (loosePieces == 0) return ' · $packText';

    return ' · $packText + $loosePieces '
        '${loosePieces == 1 ? 'item' : 'items'}';
  }
}

class _ProductThumb extends StatelessWidget {
  const _ProductThumb({
    required this.asset,
    required this.size,
    this.desaturated = false,
  });

  final String asset;
  final double size;
  final bool desaturated;

  @override
  Widget build(BuildContext context) {
    Widget image = AppImage(
      asset,
      width: size,
      height: size,
      fit: BoxFit.cover,
      placeholder: ColoredBox(
        color: AppPalette.of(context).surfaceReadonly,
        child: Icon(
          Icons.image_not_supported_outlined,
          color: AppPalette.of(context).textTertiary,
          size: size * 0.35,
        ),
      ),
    );

    if (desaturated) {
      image = ColorFiltered(
        colorFilter: const ColorFilter.matrix(<double>[
          0.2126,
          0.7152,
          0.0722,
          0,
          0,
          0.2126,
          0.7152,
          0.0722,
          0,
          0,
          0.2126,
          0.7152,
          0.0722,
          0,
          0,
          0,
          0,
          0,
          1,
          0,
        ]),
        child: image,
      );
    }

    return ClipRRect(
      borderRadius: AppRadius.smRadius,
      child: SizedBox(
        width: size,
        height: size,
        child: ColoredBox(
          color: AppPalette.of(context).surfaceReadonly,
          child: image,
        ),
      ),
    );
  }
}
