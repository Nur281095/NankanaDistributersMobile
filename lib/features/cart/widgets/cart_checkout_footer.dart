import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';
import '../../../core/widgets/buttons/app_button.dart';

/// Sticky cart footer — subtotal, delivery, total + checkout (Figma `1:1755`).
class CartCheckoutFooter extends StatelessWidget {
  const CartCheckoutFooter({
    super.key,
    required this.subtotalLabel,
    required this.deliveryLabel,
    required this.totalLabel,
    required this.onCheckout,
    this.taxLabel = 'Tax',
    this.taxValue = '',
    this.showDelivery = true,
    this.showTax = false,
    this.deliveryIsFree = false,
    this.enabled = true,
    this.errorHint,
  });

  final String subtotalLabel;
  final String deliveryLabel;
  final String taxLabel;
  final String taxValue;
  final String totalLabel;
  final bool showDelivery;
  final bool showTax;
  final bool deliveryIsFree;
  final VoidCallback? onCheckout;
  final bool enabled;
  final String? errorHint;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppPalette.of(context).surface,
      elevation: 0,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppPalette.of(context).surface,
          border: Border(
            top: BorderSide(color: AppPalette.of(context).borderDefault),
          ),
          boxShadow: [
            BoxShadow(
              color: Color(0x0D000000),
              blurRadius: 6,
              offset: Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.lg,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _FooterPriceRow(label: 'Subtotal', value: subtotalLabel),
                if (showDelivery) ...[
                  const SizedBox(height: AppSpacing.sm),
                  _FooterPriceRow(
                    label: 'Delivery Fee',
                    value: deliveryLabel,
                    valueColor: deliveryIsFree
                        ? AppPalette.of(context).brandDark
                        : AppPalette.of(context).textInk,
                  ),
                ],
                if (showTax) ...[
                  const SizedBox(height: AppSpacing.sm),
                  _FooterPriceRow(label: taxLabel, value: taxValue),
                ],
                const SizedBox(height: AppSpacing.sm),
                Divider(height: 1, color: AppPalette.of(context).borderDefault),
                const SizedBox(height: AppSpacing.sm),
                _FooterPriceRow(
                  label: 'Total',
                  value: totalLabel,
                  emphasize: true,
                ),
                const SizedBox(height: AppSpacing.lg),
                AppButton(
                  label: 'Proceed to Checkout',
                  variant: AppButtonVariant.primary,
                  onPressed: enabled ? onCheckout : null,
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
          ),
        ),
      ),
    );
  }
}

class _FooterPriceRow extends StatelessWidget {
  const _FooterPriceRow({
    required this.label,
    required this.value,
    this.valueColor,
    this.emphasize = false,
  });

  final String label;
  final String value;
  final Color? valueColor;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    final labelStyle = emphasize
        ? AppTypography.bodySemibold(
            color: AppPalette.of(context).textInk,
          ).copyWith(fontSize: 18, height: 24 / 18)
        : AppTypography.bodyRegular(
            color: AppPalette.of(context).textInk,
          ).copyWith(fontSize: 15, height: 20 / 15);

    final valueStyle = emphasize
        ? AppTypography.bodySemibold(
            color: AppPalette.of(context).brandDark,
          ).copyWith(
            fontSize: 20,
            height: 24 / 20,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.2,
          )
        : AppTypography.bodySemibold(
            color: valueColor ?? AppPalette.of(context).textInk,
          ).copyWith(fontSize: 15, height: 20 / 15);

    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: labelStyle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Text(
          value,
          textAlign: TextAlign.right,
          style: valueStyle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}
