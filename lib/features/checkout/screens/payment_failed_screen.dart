import 'package:flutter/material.dart';

import '../../../app/app_routes.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/buttons/app_button.dart';
import '../../../core/widgets/feedback/app_toast.dart';
import '../data/checkout_mock_data.dart';
import '../models/checkout_models.dart';

/// Payment failed — Figma `1:2810`.
class PaymentFailedScreen extends StatelessWidget {
  const PaymentFailedScreen({
    super.key,
    this.orderId,
    this.orderNumber = CheckoutMockData.orderNumber,
    this.paymentMethod = PaymentMethod.jazzcash,
    this.methodLabel,
    this.amountLabel,
    this.amount,
  });

  final int? orderId;
  final String orderNumber;
  final PaymentMethod paymentMethod;
  final String? methodLabel;
  final String? amountLabel;
  final double? amount;

  String get resolvedMethodLabel => methodLabel ?? paymentMethod.label;

  factory PaymentFailedScreen.fromArgs(Object? args) {
    if (args is Map) {
      final method =
          PaymentMethodX.tryParse(args['paymentMethod'] as String?) ??
          PaymentMethod.jazzcash;
      return PaymentFailedScreen(
        orderId: (args['orderId'] as num?)?.toInt(),
        orderNumber:
            args['orderNumber'] as String? ?? CheckoutMockData.orderNumber,
        paymentMethod: method,
        methodLabel: args['methodLabel'] as String?,
        amountLabel: args['amountLabel'] as String?,
        amount: (args['amount'] as num?)?.toDouble(),
      );
    }
    return const PaymentFailedScreen();
  }

  void _retry(BuildContext context) {
    if (orderId == null || orderId! <= 0) {
      AppToast.error(
        context,
        title: 'Retry unavailable',
        message: 'Missing order reference.',
      );
      return;
    }
    Navigator.of(context).pushReplacementNamed(
      AppRoutes.paymentInitiating,
      arguments: {
        'orderId': orderId,
        'orderNumber': orderNumber,
        'paymentMethod': paymentMethod.apiValue,
        'methodLabel': resolvedMethodLabel,
        if (amountLabel != null) 'amountLabel': amountLabel,
        if (amount != null) 'amount': amount,
      },
    );
  }

  void _changeMethod(BuildContext context) {
    Navigator.of(context).pushNamedAndRemoveUntil(
      AppRoutes.home,
      (route) => false,
      arguments: false,
    );
  }

  void _whatsappSupport(BuildContext context) {
    AppToast.success(
      context,
      title: 'WhatsApp support',
      message: 'Opening chat about order $orderNumber…',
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
                        color: AppPalette.of(context).dangerBgSoft,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppPalette.of(context).dangerBorderSoft,
                        ),
                      ),
                      child: Icon(
                        Icons.error_outline,
                        size: 48,
                        color: AppPalette.of(context).danger,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    Text(
                      'Payment Failed',
                      style: AppTypography.h3(
                        color: AppPalette.of(context).textInk,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'We could not complete your $resolvedMethodLabel payment. '
                      'You can retry or return home.',
                      style: AppTypography.bodyRegular(
                        color: AppPalette.of(context).textSecondary,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      'Order $orderNumber',
                      style: AppTypography.bodySemibold(
                        color: AppPalette.of(context).textSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.xxl),
                    AppButton(
                      label: 'Retry Payment',
                      icon: Icons.refresh,
                      variant: AppButtonVariant.brandFilled,
                      onPressed: () => _retry(context),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppButton(
                      label: 'Back to Home',
                      variant: AppButtonVariant.secondary,
                      onPressed: () => _changeMethod(context),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    TextButton.icon(
                      onPressed: () => _whatsappSupport(context),
                      icon: const Icon(
                        Icons.chat,
                        size: 18,
                        color: AppColors.whatsapp,
                      ),
                      label: Text(
                        'WhatsApp Support',
                        style: AppTypography.bodySemibold(
                          color: AppPalette.of(context).brandDark,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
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
