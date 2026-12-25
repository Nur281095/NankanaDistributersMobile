import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';
import '../models/order_models.dart';

/// Horizontal 4-step fulfillment progress: Received → Packed → On the way →
/// Delivered. Shows a single cancelled message instead when the order was
/// cancelled.
class OrderStatusStepper extends StatelessWidget {
  const OrderStatusStepper({super.key, required this.status});

  final FulfillmentStatus status;

  static const _steps = [
    FulfillmentStatus.received,
    FulfillmentStatus.packed,
    FulfillmentStatus.onWay,
    FulfillmentStatus.delivered,
  ];

  @override
  Widget build(BuildContext context) {
    if (status == FulfillmentStatus.cancelled ||
        status == FulfillmentStatus.outOfStock) {
      final outOfStock = status == FulfillmentStatus.outOfStock;
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: outOfStock
              ? AppPalette.of(context).warningBg
              : AppPalette.of(context).dangerBgSoft,
          borderRadius: AppRadius.smRadius,
          border: Border.all(
            color: outOfStock
                ? AppPalette.of(context).warningText.withValues(alpha: 0.35)
                : AppPalette.of(context).dangerBorderSoft,
          ),
        ),
        child: Row(
          children: [
            Icon(
              outOfStock ? Icons.inventory_2_outlined : Icons.cancel_outlined,
              size: 20,
              color: outOfStock
                  ? AppPalette.of(context).warningText
                  : AppPalette.of(context).danger,
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                outOfStock
                    ? 'Every item on this order is out of stock'
                    : 'This order was cancelled',
                style: AppTypography.bodySemibold(
                  color: outOfStock
                      ? AppPalette.of(context).warningText
                      : AppPalette.of(context).danger,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      );
    }

    final currentIndex = _steps.indexOf(status);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < _steps.length; i++)
          Expanded(
            child: _StepDot(
              step: _steps[i],
              state: i < currentIndex
                  ? _StepState.done
                  : (i == currentIndex
                        ? _StepState.current
                        : _StepState.upcoming),
              leftConnectorActive: i > 0 && i <= currentIndex,
              rightConnectorActive:
                  i < _steps.length - 1 && (i + 1) <= currentIndex,
              hasLeftConnector: i > 0,
              hasRightConnector: i < _steps.length - 1,
            ),
          ),
      ],
    );
  }
}

enum _StepState { done, current, upcoming }

class _StepDot extends StatelessWidget {
  const _StepDot({
    required this.step,
    required this.state,
    required this.hasLeftConnector,
    required this.hasRightConnector,
    required this.leftConnectorActive,
    required this.rightConnectorActive,
  });

  final FulfillmentStatus step;
  final _StepState state;
  final bool hasLeftConnector;
  final bool hasRightConnector;
  final bool leftConnectorActive;
  final bool rightConnectorActive;

  @override
  Widget build(BuildContext context) {
    final active = state != _StepState.upcoming;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(
              child: Container(
                height: 2,
                color: hasLeftConnector
                    ? (leftConnectorActive
                          ? AppPalette.of(context).brandDark
                          : AppPalette.of(context).borderDefault)
                    : Colors.transparent,
              ),
            ),
            Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: active
                    ? AppColors.brandDark
                    : AppPalette.of(context).surface,
                shape: BoxShape.circle,
                border: state == _StepState.upcoming
                    ? Border.all(
                        color: AppPalette.of(context).borderDefault,
                        width: 2,
                      )
                    : null,
              ),
              alignment: Alignment.center,
              child: state == _StepState.done
                  ? const Icon(Icons.check, size: 13, color: Colors.white)
                  : Icon(
                      _iconFor(step),
                      size: 13,
                      color: active
                          ? Colors.white
                          : AppPalette.of(context).textTertiary,
                    ),
            ),
            Expanded(
              child: Container(
                height: 2,
                color: hasRightConnector
                    ? (rightConnectorActive
                          ? AppPalette.of(context).brandDark
                          : AppPalette.of(context).borderDefault)
                    : Colors.transparent,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          step.shortLabel,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style:
              AppTypography.caption(
                color: active
                    ? AppPalette.of(context).brandDark
                    : AppPalette.of(context).textSecondary,
              ).copyWith(
                fontSize: 11,
                fontWeight: state == _StepState.current
                    ? FontWeight.w700
                    : FontWeight.w500,
              ),
        ),
      ],
    );
  }

  IconData _iconFor(FulfillmentStatus step) => switch (step) {
    FulfillmentStatus.received => Icons.receipt_long_outlined,
    FulfillmentStatus.packed => Icons.inventory_2_outlined,
    FulfillmentStatus.onWay => Icons.local_shipping_outlined,
    FulfillmentStatus.delivered => Icons.home_outlined,
    FulfillmentStatus.cancelled => Icons.cancel_outlined,
    FulfillmentStatus.outOfStock => Icons.inventory_2_outlined,
  };
}
