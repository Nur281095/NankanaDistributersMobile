import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app_routes.dart';
import '../../../core/network/error_presenter.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/buttons/app_button.dart';
import '../../../core/widgets/feedback/app_toast.dart';
import '../data/checkout_mock_data.dart';
import '../data/payments_providers.dart';
import '../models/checkout_models.dart';

/// Payment pending / confirming — Figma `1:2839`.
class PaymentPendingScreen extends ConsumerStatefulWidget {
  const PaymentPendingScreen({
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

  factory PaymentPendingScreen.fromArgs(Object? args) {
    if (args is Map) {
      final method =
          PaymentMethodX.tryParse(args['paymentMethod'] as String?) ??
          PaymentMethod.jazzcash;
      return PaymentPendingScreen(
        orderId: (args['orderId'] as num?)?.toInt(),
        orderNumber:
            args['orderNumber'] as String? ?? CheckoutMockData.orderNumber,
        paymentMethod: method,
        methodLabel: args['methodLabel'] as String?,
        amountLabel: args['amountLabel'] as String?,
        amount: (args['amount'] as num?)?.toDouble(),
      );
    }
    return const PaymentPendingScreen();
  }

  @override
  ConsumerState<PaymentPendingScreen> createState() =>
      _PaymentPendingScreenState();
}

class _PaymentPendingScreenState extends ConsumerState<PaymentPendingScreen> {
  var _refreshing = false;

  Map<String, Object?> get _args => {
    'orderId': widget.orderId,
    'orderNumber': widget.orderNumber,
    'paymentMethod': widget.paymentMethod.apiValue,
    'methodLabel': widget.resolvedMethodLabel,
    if (widget.amountLabel != null) 'amountLabel': widget.amountLabel,
    if (widget.amount != null) 'amount': widget.amount,
  };

  Future<void> _refreshStatus() async {
    final orderId = widget.orderId;
    if (orderId == null || orderId <= 0) {
      AppToast.warning(
        context,
        title: 'Checking payment status',
        message:
            'Still waiting for confirmation from ${widget.resolvedMethodLabel}.',
      );
      return;
    }

    setState(() => _refreshing = true);
    try {
      final snapshot = await ref
          .read(ordersApiProvider)
          .getPaymentSnapshot(orderId);
      if (!mounted) return;

      if (snapshot.isPaid) {
        await Navigator.of(
          context,
        ).pushReplacementNamed(AppRoutes.paymentSuccess, arguments: _args);
        return;
      }
      if (snapshot.isFailed) {
        await Navigator.of(
          context,
        ).pushReplacementNamed(AppRoutes.paymentFailed, arguments: _args);
        return;
      }

      AppToast.warning(
        context,
        title: 'Still pending',
        message: 'Waiting for confirmation from ${widget.resolvedMethodLabel}.',
      );
    } catch (error) {
      if (!mounted) return;
      AppToast.error(
        context,
        title: 'Status check failed',
        message: presentApiError(error),
      );
    } finally {
      if (mounted) setState(() => _refreshing = false);
    }
  }

  void _goToOrder(BuildContext context) {
    final id =
        widget.orderId?.toString() ?? widget.orderNumber.replaceFirst('#', '');
    Navigator.of(context).pushNamedAndRemoveUntil(
      AppRoutes.orderDetail,
      (route) => route.settings.name == AppRoutes.home || route.isFirst,
      arguments: {'orderId': id},
    );
  }

  void _retryPayment(BuildContext context) {
    final orderId = widget.orderId;
    if (orderId == null || orderId <= 0) return;
    Navigator.of(
      context,
    ).pushReplacementNamed(AppRoutes.paymentInitiating, arguments: _args);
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
                        color: AppPalette.of(context).warningBg,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppPalette.of(context).warningBorder,
                        ),
                      ),
                      child: Icon(
                        Icons.schedule,
                        size: 44,
                        color: AppPalette.of(context).warningText,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    Text(
                      'Waiting for Confirmation',
                      style: AppTypography.h3(
                        color: AppPalette.of(context).textInk,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'Your ${widget.resolvedMethodLabel} payment is being '
                      'confirmed. This usually takes a few moments.',
                      style: AppTypography.bodyRegular(
                        color: AppPalette.of(context).textSecondary,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.lg,
                        vertical: AppSpacing.md,
                      ),
                      decoration: BoxDecoration(
                        color: AppPalette.of(context).surfaceMuted,
                        borderRadius: AppRadius.smRadius,
                      ),
                      child: Column(
                        children: [
                          Text(
                            'Order ${widget.orderNumber}',
                            style: AppTypography.bodySemibold(
                              color: AppPalette.of(context).textInk,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                          ),
                          if (widget.amountLabel != null) ...[
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              widget.amountLabel!,
                              style: AppTypography.caption(
                                color: AppPalette.of(context).textSecondary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xxl),
                    AppButton(
                      label: 'Refresh Status',
                      icon: Icons.refresh,
                      variant: AppButtonVariant.brandFilled,
                      isLoading: _refreshing,
                      onPressed: _refreshing ? null : _refreshStatus,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppButton(
                      label: 'Retry Payment',
                      variant: AppButtonVariant.secondary,
                      onPressed: () => _retryPayment(context),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppButton(
                      label: 'Go to Order',
                      icon: Icons.receipt_long_outlined,
                      variant: AppButtonVariant.secondary,
                      onPressed: () => _goToOrder(context),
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
