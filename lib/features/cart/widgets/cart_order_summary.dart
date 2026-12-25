import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';
import '../../../core/widgets/buttons/app_button.dart';
import '../models/cart_models.dart';

/// Order summary card used on stock-errors layout (Figma `1:1852`).
class CartOrderSummary extends StatelessWidget {
  const CartOrderSummary({
    super.key,
    required this.itemCount,
    required this.subtotal,
    required this.deliveryFee,
    required this.tax,
    required this.total,
    required this.onCheckout,
    this.taxPercent = 0,
    this.deliveryIsFree = false,
    this.checkoutEnabled = true,
    this.errorHint,
  });

  final int itemCount;
  final double subtotal;
  final double deliveryFee;
  final bool deliveryIsFree;
  final double taxPercent;
  final double tax;
  final double total;
  final VoidCallback? onCheckout;
  final bool checkoutEnabled;
  final String? errorHint;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppPalette.of(context).surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppPalette.of(context).borderDefault),
        boxShadow: AppShadows.soft,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Order Summary',
            style: AppTypography.h4(color: AppPalette.of(context).textPrimary),
          ),
          const SizedBox(height: AppSpacing.md),
          _SummaryRow(
            label: 'Subtotal ($itemCount items)',
            value: formatRs(subtotal, withDecimals: true),
          ),
          if (deliveryFee > 0) ...[
            const SizedBox(height: AppSpacing.sm),
            _SummaryRow(
              label: 'Delivery Fee',
              value: deliveryIsFree
                  ? 'Free'
                  : formatRs(deliveryFee, withDecimals: true),
              valueColor: deliveryIsFree
                  ? AppPalette.of(context).brandDark
                  : null,
            ),
          ],
          if (taxPercent > 0 || tax > 0) ...[
            const SizedBox(height: AppSpacing.sm),
            _SummaryRow(
              label: taxPercent > 0
                  ? 'Tax (${formatTaxPercent(taxPercent)}%)'
                  : 'Tax',
              value: formatRs(tax, withDecimals: true),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          Divider(height: 1, color: AppPalette.of(context).borderDefault),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Total',
                  style: AppTypography.bodySemibold(
                    color: AppPalette.of(context).textPrimary,
                  ).copyWith(fontSize: 18, height: 24 / 18),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Text(
                formatRs(total, withDecimals: true),
                textAlign: TextAlign.right,
                style:
                    AppTypography.bodySemibold(
                      color: AppPalette.of(context).brandDark,
                    ).copyWith(
                      fontSize: 20,
                      height: 24 / 20,
                      fontWeight: FontWeight.w700,
                    ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          AppButton(
            label: 'Proceed to Checkout',
            onPressed: checkoutEnabled ? onCheckout : null,
          ),
          if (errorHint != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              errorHint!,
              style: AppTypography.caption(
                color: AppPalette.of(context).danger,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: AppTypography.bodyRegular(
              color: AppPalette.of(context).textSecondary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Text(
          value,
          textAlign: TextAlign.right,
          style: AppTypography.bodyRegular(
            color: valueColor ?? AppPalette.of(context).textInk,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}
