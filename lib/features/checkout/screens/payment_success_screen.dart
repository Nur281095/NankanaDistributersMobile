import 'package:flutter/material.dart';

import '../../../app/app_routes.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/buttons/app_button.dart';
import '../../cart/models/cart_models.dart';
import '../data/checkout_mock_data.dart';

/// Online payment success — Figma `1:2684`.
class PaymentSuccessScreen extends StatelessWidget {
  const PaymentSuccessScreen({
    super.key,
    this.orderId,
    this.orderNumber = CheckoutMockData.orderNumber,
    this.amountLabel,
    this.amount = 0,
    this.methodLabel = 'JazzCash',
  });

  final int? orderId;
  final String orderNumber;
  final String? amountLabel;
  final double amount;
  final String methodLabel;

  factory PaymentSuccessScreen.fromArgs(Object? args) {
    if (args is Map) {
      final amount = (args['amount'] as num?)?.toDouble() ?? 0;
      return PaymentSuccessScreen(
        orderId: (args['orderId'] as num?)?.toInt(),
        orderNumber:
            args['orderNumber'] as String? ?? CheckoutMockData.orderNumber,
        amountLabel:
            args['amountLabel'] as String? ??
            (amount > 0 ? formatRs(amount) : null),
        amount: amount,
        methodLabel: args['methodLabel'] as String? ?? 'JazzCash',
      );
    }
    return const PaymentSuccessScreen();
  }

  String get _amountLabel =>
      amountLabel ?? (amount > 0 ? formatRs(amount) : '');

  void _continueShopping(BuildContext context) {
    Navigator.of(
      context,
    ).pushNamedAndRemoveUntil(AppRoutes.home, (r) => false, arguments: false);
  }

  void _goToOrder(BuildContext context) {
    final id = orderId?.toString() ?? orderNumber.replaceFirst('#', '');
    Navigator.of(context).pushNamedAndRemoveUntil(
      AppRoutes.orderDetail,
      (route) => route.settings.name == AppRoutes.home || route.isFirst,
      arguments: {'orderId': id},
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppPalette.of(context).pageBackgroundCool,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.xl,
            AppSpacing.lg,
            AppSpacing.xl,
          ),
          child: Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
                decoration: BoxDecoration(
                  color: AppPalette.of(context).surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppPalette.of(
                      context,
                    ).borderDefault.withValues(alpha: 0.3),
                  ),
                  boxShadow: AppShadows.soft,
                ),
                child: Column(
                  children: [
                    Container(
                      width: 88,
                      height: 88,
                      decoration: BoxDecoration(
                        color: AppPalette.of(context).successBg,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppPalette.of(context).successBorder,
                        ),
                      ),
                      child: Icon(
                        Icons.check_circle,
                        size: 48,
                        color: AppPalette.of(context).success,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    Text(
                      'Payment Confirmed',
                      style: AppTypography.h3(
                        color: AppPalette.of(context).textInk,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'Your $methodLabel payment was successful.',
                      style: AppTypography.bodyRegular(
                        color: AppPalette.of(context).textSecondary,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      decoration: BoxDecoration(
                        color: AppPalette.of(context).surfaceTint,
                        borderRadius: AppRadius.smRadius,
                        border: Border.all(
                          color: AppPalette.of(context).alertBannerBorder,
                        ),
                      ),
                      child: Column(
                        children: [
                          if (_amountLabel.isNotEmpty) ...[
                            Text(
                              _amountLabel,
                              style: AppTypography.h1(
                                color: AppPalette.of(context).brandDark,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: AppSpacing.sm),
                          ],
                          Text(
                            'Order $orderNumber',
                            style: AppTypography.bodySemibold(
                              color: AppPalette.of(context).textSecondary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xxl),
                    AppButton(
                      label: 'Go to Order',
                      icon: Icons.receipt_long_outlined,
                      variant: AppButtonVariant.brandFilled,
                      onPressed: () => _goToOrder(context),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppButton(
                      label: 'Continue Shopping',
                      variant: AppButtonVariant.secondary,
                      onPressed: () => _continueShopping(context),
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
