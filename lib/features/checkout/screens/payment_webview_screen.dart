import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../../app/app_routes.dart';
import '../../../core/network/error_presenter.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/feedback/app_toast.dart';
import '../../cart/models/cart_models.dart';
import '../data/checkout_mock_data.dart';
import '../data/payment_webview_html.dart';
import '../data/payments_api.dart';
import '../data/payments_providers.dart';
import '../models/checkout_models.dart';

/// Real gateway WebView — loads JazzCash redirect or Easypaisa POST form.
class PaymentWebViewScreen extends ConsumerStatefulWidget {
  const PaymentWebViewScreen({
    super.key,
    required this.orderId,
    required this.initiation,
    this.orderNumber = CheckoutMockData.orderNumber,
    this.paymentMethod = PaymentMethod.jazzcash,
    this.methodLabel,
    this.amountLabel,
    this.amount,
  });

  final int orderId;
  final PaymentInitiation initiation;
  final String orderNumber;
  final PaymentMethod paymentMethod;
  final String? methodLabel;
  final String? amountLabel;
  final double? amount;

  String get resolvedMethodLabel => methodLabel ?? paymentMethod.label;

  String get resolvedAmountLabel =>
      amountLabel ?? (amount != null ? formatRs(amount!) : '');

  factory PaymentWebViewScreen.fromArgs(Object? args) {
    if (args is Map) {
      final initiation = args['initiation'];
      if (initiation is! PaymentInitiation) {
        throw ArgumentError('PaymentWebViewScreen requires initiation payload');
      }
      final method =
          PaymentMethodX.tryParse(args['paymentMethod'] as String?) ??
          PaymentMethod.jazzcash;
      return PaymentWebViewScreen(
        orderId: (args['orderId'] as num?)?.toInt() ?? 0,
        initiation: initiation,
        orderNumber:
            args['orderNumber'] as String? ?? CheckoutMockData.orderNumber,
        paymentMethod: method,
        methodLabel: args['methodLabel'] as String?,
        amountLabel: args['amountLabel'] as String?,
        amount: (args['amount'] as num?)?.toDouble(),
      );
    }
    throw ArgumentError('PaymentWebViewScreen requires route arguments');
  }

  @override
  ConsumerState<PaymentWebViewScreen> createState() =>
      _PaymentWebViewScreenState();
}

class _PaymentWebViewScreenState extends ConsumerState<PaymentWebViewScreen> {
  late final WebViewController _controller;
  var _loading = true;
  var _confirming = false;
  var _finished = false;

  Map<String, Object?> get _resultArgs => {
    'orderId': widget.orderId,
    'orderNumber': widget.orderNumber,
    'paymentMethod': widget.paymentMethod.apiValue,
    'methodLabel': widget.resolvedMethodLabel,
    if (widget.resolvedAmountLabel.isNotEmpty)
      'amountLabel': widget.resolvedAmountLabel,
    if (widget.amount != null) 'amount': widget.amount,
  };

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) {
            if (!_finished && mounted) setState(() => _loading = true);
          },
          onPageFinished: (_) {
            if (!_finished && mounted) setState(() => _loading = false);
          },
          onNavigationRequest: (request) {
            if (isPaymentCallbackUrl(request.url)) {
              // ignore: discarded_futures
              _onGatewayReturn();
              return NavigationDecision.prevent;
            }
            return NavigationDecision.navigate;
          },
          onWebResourceError: (error) {
            if (_finished || _confirming) return;
            // Ignore subframe / cancelled loads; surface main-frame failures.
            if (error.isForMainFrame ?? true) {
              AppToast.warning(
                context,
                title: 'Connection issue',
                message: error.description,
              );
            }
          },
        ),
      );

    // ignore: discarded_futures
    _loadGateway();
  }

  Future<void> _loadGateway() async {
    final initiation = widget.initiation;
    if (initiation.usesGetRedirect) {
      await _controller.loadRequest(Uri.parse(initiation.redirectUrl!));
      return;
    }

    if (initiation.actionUrl.isEmpty) {
      if (!mounted) return;
      AppToast.error(
        context,
        title: 'Payment unavailable',
        message: 'Gateway URL missing.',
      );
      _goFailed();
      return;
    }

    final html = buildAutoSubmitPaymentForm(
      actionUrl: initiation.actionUrl,
      fields: initiation.fields,
    );
    await _controller.loadHtmlString(html, baseUrl: initiation.actionUrl);
  }

  Future<void> _onGatewayReturn() async {
    if (_confirming || _finished) return;
    setState(() {
      _confirming = true;
      _loading = true;
    });

    try {
      final status = await _pollPaymentStatus();
      if (!mounted) return;
      _finished = true;
      switch (status) {
        case _PaymentOutcome.paid:
          await Navigator.of(context).pushReplacementNamed(
            AppRoutes.paymentSuccess,
            arguments: _resultArgs,
          );
        case _PaymentOutcome.failed:
          await Navigator.of(context).pushReplacementNamed(
            AppRoutes.paymentFailed,
            arguments: _resultArgs,
          );
        case _PaymentOutcome.pending:
          await Navigator.of(context).pushReplacementNamed(
            AppRoutes.paymentPending,
            arguments: _resultArgs,
          );
      }
    } catch (error) {
      if (!mounted) return;
      _finished = true;
      AppToast.error(
        context,
        title: 'Could not confirm payment',
        message: presentApiError(error),
      );
      await Navigator.of(
        context,
      ).pushReplacementNamed(AppRoutes.paymentPending, arguments: _resultArgs);
    }
  }

  Future<_PaymentOutcome> _pollPaymentStatus() async {
    final api = ref.read(ordersApiProvider);
    for (var attempt = 0; attempt < 10; attempt++) {
      final snapshot = await api.getPaymentSnapshot(widget.orderId);
      if (snapshot.isPaid) return _PaymentOutcome.paid;
      if (snapshot.isFailed) return _PaymentOutcome.failed;
      await Future<void>.delayed(const Duration(milliseconds: 800));
    }
    return _PaymentOutcome.pending;
  }

  Future<void> _confirmLeave() async {
    if (_confirming || _finished) return;
    final leave = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppPalette.of(context).surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: Text(
          'Leave payment?',
          style: AppTypography.h4(color: AppPalette.of(context).textInk),
        ),
        content: Text(
          'Your payment is not complete. If you leave now, you can retry '
          'from your order later.',
          style: AppTypography.bodyRegular(
            color: AppPalette.of(context).textSecondary,
          ),
        ),
        actionsAlignment: MainAxisAlignment.end,
        actionsOverflowDirection: VerticalDirection.down,
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(
              'Continue Payment',
              style: AppTypography.bodySemibold(
                color: AppPalette.of(context).brandDark,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(
              'Leave Payment',
              style: AppTypography.bodySemibold(
                color: AppPalette.of(context).danger,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );

    if (leave == true && mounted) {
      _finished = true;
      await Navigator.of(
        context,
      ).pushReplacementNamed(AppRoutes.paymentPending, arguments: _resultArgs);
    }
  }

  void _goFailed() {
    _finished = true;
    Navigator.of(
      context,
    ).pushReplacementNamed(AppRoutes.paymentFailed, arguments: _resultArgs);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          // ignore: discarded_futures
          _confirmLeave();
        }
      },
      child: Scaffold(
        backgroundColor: AppPalette.of(context).pageBackgroundCool,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.sm,
                  AppSpacing.sm,
                  AppSpacing.sm,
                  0,
                ),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: _confirming ? null : _confirmLeave,
                      icon: Icon(
                        Icons.close,
                        color: AppPalette.of(context).textInk,
                      ),
                      tooltip: 'Close',
                    ),
                    Expanded(
                      child: Text(
                        _confirming ? 'Confirming payment…' : 'Secure Checkout',
                        style: AppTypography.bodySemibold(
                          color: AppPalette.of(context).textInk,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
              ),
              if (_loading || _confirming)
                LinearProgressIndicator(
                  minHeight: 2,
                  color: AppPalette.of(context).brandPrimary,
                ),
              Expanded(
                child: Stack(
                  children: [
                    WebViewWidget(controller: _controller),
                    if (_confirming)
                      ColoredBox(
                        color: AppPalette.of(
                          context,
                        ).pageBackgroundCool.withValues(alpha: 0.92),
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CircularProgressIndicator(
                                color: AppPalette.of(context).brandPrimary,
                              ),
                              const SizedBox(height: AppSpacing.lg),
                              Text(
                                'Confirming your payment…',
                                style: AppTypography.bodySemibold(
                                  color: AppPalette.of(context).textInk,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                'Order ${widget.orderNumber}',
                                style: AppTypography.caption(
                                  color: AppPalette.of(context).textSecondary,
                                ),
                              ),
                            ],
                          ),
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

enum _PaymentOutcome { paid, failed, pending }
