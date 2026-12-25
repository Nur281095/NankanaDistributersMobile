import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';
import '../models/checkout_models.dart';
import 'payment_brand_badge.dart';

/// Payment method selectable card (COD / JazzCash / Easypaisa).
class PaymentMethodCard extends StatelessWidget {
  const PaymentMethodCard({
    super.key,
    required this.method,
    required this.selected,
    required this.onTap,
  });

  final PaymentMethod method;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected
          ? AppPalette.of(context).brandDark.withValues(alpha: 0.05)
          : AppPalette.of(context).pageBackgroundCool,
      borderRadius: AppRadius.smRadius,
      child: InkWell(
        borderRadius: AppRadius.smRadius,
        onTap: onTap,
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.all(selected ? 18 : 17),
          decoration: BoxDecoration(
            borderRadius: AppRadius.smRadius,
            border: Border.all(
              color: selected
                  ? AppPalette.of(context).brandDark
                  : AppPalette.of(context).borderDefault,
              width: selected ? 2 : 1,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Icon(
                  selected
                      ? Icons.radio_button_checked
                      : Icons.radio_button_off,
                  size: 22,
                  color: selected
                      ? AppPalette.of(context).brandDark
                      : AppPalette.of(context).textTertiary,
                ),
              ),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            method.label,
                            style: AppTypography.bodySemibold(
                              color: AppPalette.of(context).textInk,
                            ).copyWith(letterSpacing: 0.28),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        _TrailingMark(method: method),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      method.helper,
                      style: AppTypography.bodyRegular(
                        color: AppPalette.of(context).textSecondary,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TrailingMark extends StatelessWidget {
  const _TrailingMark({required this.method});

  final PaymentMethod method;

  @override
  Widget build(BuildContext context) {
    if (method == PaymentMethod.cod) {
      return Icon(
        Icons.local_shipping_outlined,
        size: 20,
        color: AppPalette.of(context).brandDark,
      );
    }
    return PaymentBrandBadge(method: method);
  }
}
