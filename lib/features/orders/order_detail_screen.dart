import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/app_routes.dart';
import '../../core/network/error_presenter.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/buttons/app_button.dart';
import '../../core/widgets/feedback/app_toast.dart';
import '../../core/widgets/media/app_image.dart';
import '../../core/widgets/navigation/app_top_bar.dart';
import '../cart/models/cart_models.dart';
import '../checkout/models/checkout_models.dart';
import '../checkout/widgets/payment_brand_badge.dart';
import '../loyalty/providers.dart';
import 'data/orders_api.dart';
import 'data/orders_providers.dart';
import 'models/order_models.dart';
import 'widgets/cancel_order_dialog.dart';
import 'widgets/order_chip.dart';
import 'widgets/order_status_stepper.dart';

/// Order detail — loads `GET /orders/{id}` with cancel + pay-now actions.
class OrderDetailScreen extends ConsumerStatefulWidget {
  const OrderDetailScreen({super.key, required this.orderId});

  final String orderId;

  factory OrderDetailScreen.fromArgs(Object? args) {
    if (args is Map) {
      final raw = args['orderId'] ?? args['id'];
      final id = switch (raw) {
        final int n => '$n',
        final num n => '${n.toInt()}',
        final String s => s,
        _ => '',
      };
      return OrderDetailScreen(orderId: id);
    }
    if (args is String) return OrderDetailScreen(orderId: args);
    if (args is int) return OrderDetailScreen(orderId: '$args');
    return const OrderDetailScreen(orderId: '');
  }

  @override
  ConsumerState<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends ConsumerState<OrderDetailScreen> {
  OrderDetail? _detail;
  bool _loading = true;
  bool _cancelling = false;
  String? _error;
  String _countdown = '';
  Timer? _countdownTimer;

  int? get _numericId => int.tryParse(widget.orderId);

  @override
  void initState() {
    super.initState();
    // ignore: discarded_futures
    _load();
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    final id = _numericId;
    if (id == null || id <= 0) {
      setState(() {
        _loading = false;
        _error = 'Invalid order reference.';
        _detail = null;
      });
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final detail = await ref.read(ordersApiProvider).getOrder(id);
      if (!mounted) return;
      setState(() {
        _detail = detail;
        _loading = false;
      });
      _startCountdown(detail);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = presentApiError(error);
        _detail = null;
      });
    }
  }

  void _startCountdown(OrderDetail detail) {
    _countdownTimer?.cancel();
    void tick() {
      final label = formatCancelCountdown(detail.cancellationDeadline);
      if (!mounted) return;
      setState(() => _countdown = label);
      if (label.isEmpty && detail.canCancel) {
        // Window expired — refresh so canCancel updates from server.
        _countdownTimer?.cancel();
      }
    }

    tick();
    if (detail.canCancel && detail.cancellationDeadline != null) {
      _countdownTimer = Timer.periodic(
        const Duration(seconds: 1),
        (_) => tick(),
      );
    }
  }

  void _whatsappSupport() {
    final number = _detail?.orderNumber ?? widget.orderId;
    AppToast.success(
      context,
      title: 'WhatsApp support',
      message: 'Opening chat about order $number…',
    );
  }

  Future<void> _cancelOrder(OrderDetail detail) async {
    final id = detail.numericId;
    if (id == null) return;

    final confirmed = await showCancelOrderDialog(
      context,
      orderNumber: detail.orderNumber,
    );
    if (confirmed != true || !mounted) return;

    setState(() => _cancelling = true);
    try {
      final updated = await ref.read(ordersApiProvider).cancelOrder(id);
      if (!mounted) return;
      // Cancelling returns any redeemed points.
      ref.invalidate(loyaltySummaryProvider);
      AppToast.success(
        context,
        title: 'Order cancelled',
        message: '${detail.orderNumber} has been cancelled.',
      );
      setState(() {
        _detail = updated;
        _cancelling = false;
        _countdown = '';
      });
      _countdownTimer?.cancel();
    } catch (error) {
      if (!mounted) return;
      setState(() => _cancelling = false);
      AppToast.error(
        context,
        title: 'Cancel failed',
        message: presentApiError(error),
      );
    }
  }

  bool _canCancelLive(OrderDetail detail) {
    if (!detail.canCancel) return false;
    final deadline = detail.cancellationDeadline;
    if (deadline == null) return true;
    return deadline.isAfter(DateTime.now());
  }

  Future<void> _payNow(OrderDetail detail) async {
    final id = detail.numericId;
    if (id == null) return;
    await Navigator.of(context).pushNamed(
      AppRoutes.paymentInitiating,
      arguments: {
        'orderId': id,
        'orderNumber': detail.orderNumber,
        'paymentMethod': detail.paymentMethodApi,
        'methodLabel': detail.paymentMethodLabel,
        'amountLabel': formatRs(detail.grandTotal),
        'amount': detail.grandTotal,
      },
    );
    if (mounted) await _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppPalette.of(context).pageBackgroundCool,
      appBar: const AppBackTopBar(title: 'Order Detail'),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return Center(
        child: CircularProgressIndicator(
          color: AppPalette.of(context).brandPrimary,
        ),
      );
    }

    if (_error != null) {
      return _OrderErrorState(message: _error!, onRetry: _load);
    }

    final detail = _detail;
    if (detail == null) {
      return const _OrderNotFound();
    }

    final canCancelNow = _canCancelLive(detail);

    return Column(
      children: [
        Expanded(
          child: RefreshIndicator(
            color: AppPalette.of(context).brandPrimary,
            onRefresh: _load,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.xl,
              ),
              children: [
                _HeaderCard(detail: detail),
                const SizedBox(height: AppSpacing.lg),
                _SectionCard(
                  title: 'Order Status',
                  icon: Icons.local_shipping_outlined,
                  child: OrderStatusStepper(status: detail.fulfillment),
                ),
                const SizedBox(height: AppSpacing.lg),
                _ItemsCard(items: detail.items),
                const SizedBox(height: AppSpacing.lg),
                _SectionCard(
                  title: 'Delivery',
                  icon: Icons.storefront_outlined,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        detail.deliveryName,
                        style: AppTypography.bodySemibold(
                          color: AppPalette.of(context).textInk,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        detail.deliveryAddress,
                        style: AppTypography.bodyRegular(
                          color: AppPalette.of(context).textSecondary,
                        ),
                        maxLines: 4,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                _PaymentCard(detail: detail),
                const SizedBox(height: AppSpacing.lg),
                _PricingCard(detail: detail),
                if (detail.pointsEarned > 0 ||
                    detail.pointsRedeemed > 0 ||
                    detail.giftName != null) ...[
                  const SizedBox(height: AppSpacing.lg),
                  _PointsCard(detail: detail),
                ],
                if (detail.timeline.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.lg),
                  _TimelineCard(events: detail.timeline),
                ],
              ],
            ),
          ),
        ),
        _BottomActions(
          detail: detail,
          countdown: _countdown,
          canCancel: canCancelNow,
          cancelling: _cancelling,
          onWhatsapp: _whatsappSupport,
          onCancel: () => _cancelOrder(detail),
          onPayNow: detail.canPayNow ? () => _payNow(detail) : null,
        ),
      ],
    );
  }
}

class _OrderErrorState extends StatelessWidget {
  const _OrderErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Could not load order',
              style: AppTypography.h4(color: AppPalette.of(context).textInk),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              message,
              style: AppTypography.bodyRegular(
                color: AppPalette.of(context).textSecondary,
              ),
              textAlign: TextAlign.center,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: AppSpacing.lg),
            AppButton(
              label: 'Try again',
              variant: AppButtonVariant.brandFilled,
              onPressed: onRetry,
            ),
          ],
        ),
      ),
    );
  }
}

class _OrderNotFound extends StatelessWidget {
  const _OrderNotFound();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.search_off,
              size: 48,
              color: AppPalette.of(context).textTertiary,
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Order not found',
              style: AppTypography.h4(color: AppPalette.of(context).textInk),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              "We couldn't find details for this order.",
              style: AppTypography.bodyRegular(
                color: AppPalette.of(context).textSecondary,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _HeaderCard extends StatelessWidget {
  const _HeaderCard({required this.detail});

  final OrderDetail detail;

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
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  detail.orderNumber,
                  style: AppTypography.h4(
                    color: AppPalette.of(context).textInk,
                  ).copyWith(fontSize: 18, height: 24 / 18),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  detail.placedAtLabel,
                  style: AppTypography.caption(
                    color: AppPalette.of(context).textSecondary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [OrderChip.fulfillment(detail.fulfillment)],
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.icon,
    required this.child,
  });

  final String title;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppPalette.of(context).surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppPalette.of(context).borderDefault),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: AppPalette.of(context).brandDark),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  title,
                  style: AppTypography.bodySemibold(
                    color: AppPalette.of(context).textInk,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          child,
        ],
      ),
    );
  }
}

class _ItemsCard extends StatelessWidget {
  const _ItemsCard({required this.items});

  final List<OrderLineItem> items;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppPalette.of(context).surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppPalette.of(context).borderDefault),
        boxShadow: AppShadows.soft,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.sm,
            ),
            child: Text(
              'Items (${items.length})',
              style: AppTypography.bodySemibold(
                color: AppPalette.of(context).textInk,
              ),
            ),
          ),
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0)
              Padding(
                padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                child: Divider(
                  height: 1,
                  color: AppPalette.of(context).borderLight,
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.lg,
                AppSpacing.lg,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: AppRadius.smRadius,
                    child: ColoredBox(
                      color: AppPalette.of(context).surface,
                      child: SizedBox(
                        width: 52,
                        height: 52,
                        child:
                            items[i].imageAsset == null ||
                                items[i].imageAsset!.isEmpty
                            ? Icon(
                                Icons.inventory_2_outlined,
                                color: AppPalette.of(context).textTertiary,
                              )
                            : AppImage(
                                items[i].imageAsset!,
                                fit: BoxFit.contain,
                                width: 52,
                                height: 52,
                                placeholder: Icon(
                                  Icons.inventory_2_outlined,
                                  color: AppPalette.of(context).textTertiary,
                                ),
                              ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          items[i].name,
                          style: AppTypography.bodySemibold(
                            color: items[i].isOutOfStock
                                ? AppPalette.of(context).textSecondary
                                : AppPalette.of(context).textInk,
                          ),
                        ),
                        if (items[i].isOutOfStock) ...[
                          const SizedBox(height: 2),
                          Text(
                            'Out of stock — not supplied',
                            style: AppTypography.caption(
                              color: AppPalette.of(context).warningText,
                            ),
                          ),
                        ],
                        if (items[i].sku != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            'SKU: ${items[i].sku}',
                            style: AppTypography.caption(
                              color: AppPalette.of(context).textSecondary,
                            ),
                          ),
                        ],
                        if (items[i].compareAtPrice != null &&
                            items[i].compareAtPrice! > items[i].unitPrice)
                          Text(
                            'Was ${formatRs(items[i].compareAtPrice!)} · Saved ${formatRs((items[i].compareAtPrice! - items[i].unitPrice) * items[i].qty)}',
                            style: AppTypography.caption(
                              color: AppPalette.of(context).success,
                            ),
                          ),
                        const SizedBox(height: 4),
                        Text(
                          'Qty ${items[i].qty} · ${formatRs(items[i].unitPrice)} each',
                          style: AppTypography.caption(
                            color: AppPalette.of(context).textSecondary,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Align(
                          alignment: Alignment.centerRight,
                          child: Text(
                            formatRs(items[i].lineTotal),
                            style: AppTypography.bodySemibold(
                              color: AppPalette.of(context).brandDark,
                            ).copyWith(fontSize: 15, height: 20 / 15),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _PaymentCard extends StatelessWidget {
  const _PaymentCard({required this.detail});

  final OrderDetail detail;

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      title: 'Payment',
      icon: Icons.payments_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Method',
                  style: AppTypography.bodyRegular(
                    color: AppPalette.of(context).textSecondary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Flexible(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: detail.isOnlinePayment
                      ? PaymentBrandBadge(
                          method: detail.isJazzCash
                              ? PaymentMethod.jazzcash
                              : PaymentMethod.easypaisa,
                        )
                      : Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.local_shipping_outlined,
                              size: 16,
                              color: AppPalette.of(context).brandDark,
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            Flexible(
                              child: Text(
                                detail.paymentMethodLabel,
                                style: AppTypography.bodySemibold(
                                  color: AppPalette.of(context).textInk,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                softWrap: false,
                                textAlign: TextAlign.right,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Status',
                  style: AppTypography.bodyRegular(
                    color: AppPalette.of(context).textSecondary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Align(
                alignment: Alignment.centerRight,
                child: OrderChip.payment(detail.payment),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PointsCard extends StatelessWidget {
  const _PointsCard({required this.detail});

  final OrderDetail detail;

  @override
  Widget build(BuildContext context) {
    final returned =
        detail.fulfillment == FulfillmentStatus.cancelled ||
        detail.fulfillment == FulfillmentStatus.outOfStock;
    final style = AppTypography.bodyRegular(
      color: AppPalette.of(context).textInk,
    );
    return _SectionCard(
      title: 'Loyalty points',
      icon: Icons.stars_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (detail.pointsEarned > 0)
            Text('Points earned: ${detail.pointsEarned}', style: style),
          if (detail.pointsRedeemed > 0)
            Text(
              'Points used: ${detail.pointsRedeemed}'
              '${returned ? ' (returned)' : ''}',
              style: style,
            ),
          if (detail.giftName != null)
            Text(
              'Free gift: ${detail.giftName}'
              '${returned ? ' (cancelled)' : ''}',
              style: style,
            ),
        ],
      ),
    );
  }
}

class _PricingCard extends StatelessWidget {
  const _PricingCard({required this.detail});

  final OrderDetail detail;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppPalette.of(context).surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppPalette.of(context).borderDefault),
      ),
      child: Column(
        children: [
          _row(context, 'Subtotal', formatRs(detail.subtotal)),
          if (detail.deliveryFee > 0) ...[
            const SizedBox(height: AppSpacing.sm),
            _row(context, 'Delivery Fee', formatRs(detail.deliveryFee)),
          ],
          if (detail.discountAmount > 0) ...[
            const SizedBox(height: AppSpacing.sm),
            _row(
              context,
              detail.pointsRedeemed > 0 ? 'Points discount' : 'Discount',
              '- ${formatRs(detail.discountAmount)}',
              valueColor: AppPalette.of(context).brandDark,
            ),
          ],
          if (detail.tax > 0 || detail.taxPercent > 0) ...[
            const SizedBox(height: AppSpacing.sm),
            _row(
              context,
              detail.taxPercent > 0
                  ? 'Tax (${formatTaxPercent(detail.taxPercent)}%)'
                  : 'Tax',
              formatRs(detail.tax, withDecimals: true),
            ),
          ],
          if (detail.refundDue > 0) ...[
            const SizedBox(height: AppSpacing.sm),
            _row(
              context,
              'Refund due',
              formatRs(detail.refundDue, withDecimals: true),
              valueColor: AppPalette.of(context).warningText,
            ),
          ],
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: Divider(
              height: 1,
              color: AppPalette.of(context).borderDefault,
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'Grand Total',
                style: AppTypography.h4(
                  color: AppPalette.of(context).textInk,
                ).copyWith(fontSize: 18, height: 24 / 18),
              ),
              Text(
                formatRs(detail.grandTotal),
                textAlign: TextAlign.right,
                style: AppTypography.h1(
                  color: AppPalette.of(context).brandDark,
                ).copyWith(fontSize: 22, height: 28 / 22),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _row(
    BuildContext context,
    String label,
    String value, {
    Color? valueColor,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            label,
            style: AppTypography.bodyRegular(
              color: AppPalette.of(context).textSecondary,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.lg),
        Text(
          value,
          textAlign: TextAlign.right,
          style:
              AppTypography.bodyRegular(
                color: valueColor ?? AppPalette.of(context).textSecondary,
              ).copyWith(
                fontWeight: valueColor != null
                    ? FontWeight.w600
                    : FontWeight.w400,
              ),
        ),
      ],
    );
  }
}

class _TimelineCard extends StatelessWidget {
  const _TimelineCard({required this.events});

  final List<OrderTimelineEvent> events;

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      title: 'Order Timeline',
      icon: Icons.timeline_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < events.length; i++) ...[
            if (i > 0) const SizedBox(height: AppSpacing.md),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 3),
                  child: Icon(
                    events[i].isLatest
                        ? Icons.radio_button_checked
                        : Icons.check_circle,
                    size: 16,
                    color: events[i].isLatest
                        ? AppPalette.of(context).brandDark
                        : AppPalette.of(context).textTertiary,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        events[i].title,
                        style: events[i].isLatest
                            ? AppTypography.bodySemibold(
                                color: AppPalette.of(context).textInk,
                              )
                            : AppTypography.bodyRegular(
                                color: AppPalette.of(context).textSecondary,
                              ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        events[i].timeLabel,
                        style: AppTypography.caption(
                          color: AppPalette.of(context).textSecondary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _BottomActions extends StatelessWidget {
  const _BottomActions({
    required this.detail,
    required this.countdown,
    required this.canCancel,
    required this.cancelling,
    required this.onWhatsapp,
    required this.onCancel,
    this.onPayNow,
  });

  final OrderDetail detail;
  final String countdown;
  final bool canCancel;
  final bool cancelling;
  final VoidCallback onWhatsapp;
  final VoidCallback onCancel;
  final VoidCallback? onPayNow;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppPalette.of(context).pageBackgroundCool,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppPalette.of(context).pageBackgroundCool,
          border: Border(
            top: BorderSide(color: AppPalette.of(context).borderDefault),
          ),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (onPayNow != null) ...[
                  AppButton(
                    label: 'Pay now',
                    icon: Icons.lock_outline,
                    variant: AppButtonVariant.brandFilled,
                    onPressed: onPayNow,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                ],
                SizedBox(
                  width: double.infinity,
                  height: AppSpacing.controlHeight,
                  child: OutlinedButton.icon(
                    onPressed: onWhatsapp,
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.whatsapp),
                      shape: RoundedRectangleBorder(
                        borderRadius: AppRadius.xsRadius,
                      ),
                    ),
                    icon: const Icon(
                      Icons.chat,
                      size: 18,
                      color: AppColors.whatsapp,
                    ),
                    label: Text(
                      'WhatsApp Support',
                      style: AppTypography.bodySemibold(
                        color: AppColors.whatsapp,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                if (canCancel) ...[
                  const SizedBox(height: AppSpacing.sm),
                  SizedBox(
                    width: double.infinity,
                    height: AppSpacing.controlHeight,
                    child: OutlinedButton.icon(
                      onPressed: cancelling ? null : onCancel,
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: AppPalette.of(context).danger),
                        shape: RoundedRectangleBorder(
                          borderRadius: AppRadius.xsRadius,
                        ),
                      ),
                      icon: cancelling
                          ? SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppPalette.of(context).danger,
                              ),
                            )
                          : Icon(
                              Icons.cancel_outlined,
                              size: 18,
                              color: AppPalette.of(context).danger,
                            ),
                      label: Text(
                        cancelling ? 'Cancelling…' : 'Cancel Order',
                        style: AppTypography.bodySemibold(
                          color: AppPalette.of(context).danger,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  if (countdown.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Cancellable for $countdown',
                      style: AppTypography.caption(
                        color: AppPalette.of(context).textSecondary,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
