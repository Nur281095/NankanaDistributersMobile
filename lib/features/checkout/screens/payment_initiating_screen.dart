import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app_routes.dart';
import '../../../core/network/error_presenter.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/feedback/app_toast.dart';
import '../data/checkout_mock_data.dart';
import '../data/payments_providers.dart';
import '../models/checkout_models.dart';

/// Payment initiating loader — calls `POST /payments/initiate` then opens WebView.
class PaymentInitiatingScreen extends ConsumerStatefulWidget {
  const PaymentInitiatingScreen({
    super.key,
    required this.orderId,
    this.orderNumber = CheckoutMockData.orderNumber,
    this.paymentMethod = PaymentMethod.jazzcash,
    this.methodLabel,
    this.amountLabel,
    this.amount,
  });

  final int orderId;
  final String orderNumber;
  final PaymentMethod paymentMethod;
  final String? methodLabel;
  final String? amountLabel;
  final double? amount;

  String get resolvedMethodLabel => methodLabel ?? paymentMethod.label;

  factory PaymentInitiatingScreen.fromArgs(Object? args) {
    if (args is Map) {
      final method =
          PaymentMethodX.tryParse(args['paymentMethod'] as String?) ??
          PaymentMethod.jazzcash;
      return PaymentInitiatingScreen(
        orderId: (args['orderId'] as num?)?.toInt() ?? 0,
        orderNumber:
            args['orderNumber'] as String? ?? CheckoutMockData.orderNumber,
        paymentMethod: method,
        methodLabel: args['methodLabel'] as String?,
        amountLabel: args['amountLabel'] as String?,
        amount: (args['amount'] as num?)?.toDouble(),
      );
    }
    return const PaymentInitiatingScreen(orderId: 0);
  }

  @override
  ConsumerState<PaymentInitiatingScreen> createState() =>
      _PaymentInitiatingScreenState();
}

class _PaymentInitiatingScreenState
    extends ConsumerState<PaymentInitiatingScreen> {
  String? _error;
  var _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    // ignore: discarded_futures
    _initiate();
  }

  Future<void> _initiate() async {
    if (widget.orderId <= 0 || !widget.paymentMethod.isOnline) {
      setState(() => _error = 'Missing order or payment method.');
      return;
    }

    try {
      final initiation = await ref
          .read(paymentsApiProvider)
          .initiate(
            orderId: widget.orderId,
            paymentMethod: widget.paymentMethod,
          );
      if (!mounted) return;

      await Navigator.of(context).pushReplacementNamed(
        AppRoutes.paymentWebView,
        arguments: {
          'orderId': widget.orderId,
          'orderNumber': widget.orderNumber,
          'paymentMethod': widget.paymentMethod.apiValue,
          'methodLabel': widget.resolvedMethodLabel,
          if (widget.amountLabel != null) 'amountLabel': widget.amountLabel,
          if (widget.amount != null) 'amount': widget.amount,
          'initiation': initiation,
        },
      );
    } catch (error) {
      if (!mounted) return;
      final message = presentApiError(error);
      setState(() => _error = message);
      AppToast.error(context, title: 'Payment unavailable', message: message);
    }
  }

  void _retry() {
    setState(() => _error = null);
    // ignore: discarded_futures
    _initiate();
  }

  void _goHome() {
    Navigator.of(context).pushNamedAndRemoveUntil(
      AppRoutes.home,
      (route) => false,
      arguments: false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasError = _error != null;

    return Scaffold(
      backgroundColor: AppPalette.of(context).pageBackgroundCool,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight:
                  MediaQuery.sizeOf(context).height -
                  MediaQuery.paddingOf(context).vertical -
                  AppSpacing.lg * 2,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.sm,
                  ),
                  decoration: BoxDecoration(
                    color: AppPalette.of(context).alertBannerBg,
                    borderRadius: AppRadius.pillRadius,
                    border: Border.all(
                      color: AppPalette.of(context).alertBannerBorder,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.lock_outline,
                        size: 16,
                        color: AppPalette.of(context).brandPrimary,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Text(
                        'Secure payment',
                        style: AppTypography.caption(
                          color: AppPalette.of(context).brandPrimary,
                        ).copyWith(fontWeight: FontWeight.w600),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xxxl),
                if (hasError)
                  Icon(
                    Icons.error_outline,
                    size: 48,
                    color: AppPalette.of(context).danger,
                  )
                else
                  SizedBox(
                    width: 48,
                    height: 48,
                    child: CircularProgressIndicator(
                      strokeWidth: 3,
                      color: AppPalette.of(context).brandPrimary,
                    ),
                  ),
                const SizedBox(height: AppSpacing.xl),
                Text(
                  hasError
                      ? 'Could not open payment'
                      : 'Opening ${widget.resolvedMethodLabel}...',
                  style: AppTypography.h4(
                    color: AppPalette.of(context).textInk,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Order ${widget.orderNumber}',
                  style: AppTypography.bodyRegular(
                    color: AppPalette.of(context).textSecondary,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (hasError) ...[
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    _error!,
                    style: AppTypography.bodyRegular(
                      color: AppPalette.of(context).textSecondary,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  TextButton(
                    onPressed: _retry,
                    child: Text(
                      'Try again',
                      style: AppTypography.bodySemibold(
                        color: AppPalette.of(context).brandDark,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: _goHome,
                    child: Text(
                      'Back to home',
                      style: AppTypography.bodyRegular(
                        color: AppPalette.of(context).textSecondary,
                      ),
                    ),
                  ),
                ] else ...[
                  const SizedBox(height: AppSpacing.xxl),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    decoration: BoxDecoration(
                      color: AppPalette.of(context).warningBg,
                      borderRadius: AppRadius.smRadius,
                      border: Border.all(
                        color: AppPalette.of(context).warningBorder,
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.warning_amber_outlined,
                          size: 20,
                          color: AppPalette.of(context).warningText,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            'Please do not close this screen while we open '
                            'the payment gateway.',
                            style: AppTypography.bodyRegular(
                              color: AppPalette.of(context).warningText,
                            ),
                            maxLines: 4,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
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
