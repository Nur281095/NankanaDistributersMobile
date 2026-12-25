/// Orders domain models.
library;

enum OrderListTab { current, delivered, cancelled }

extension OrderListTabX on OrderListTab {
  String get apiValue => name;

  String get label => switch (this) {
    OrderListTab.current => 'Current',
    OrderListTab.delivered => 'Delivered',
    OrderListTab.cancelled => 'Cancelled',
  };
}

enum FulfillmentStatus {
  received,
  packed,
  onWay,
  delivered,
  cancelled,
  outOfStock,
}

extension FulfillmentStatusX on FulfillmentStatus {
  String get label => switch (this) {
    FulfillmentStatus.received => 'Just placed',
    FulfillmentStatus.packed => 'In progress',
    FulfillmentStatus.onWay => 'On way',
    FulfillmentStatus.delivered => 'Delivered',
    FulfillmentStatus.cancelled => 'Cancelled',
    FulfillmentStatus.outOfStock => 'Out of stock',
  };

  /// Short label used inside the fixed-width [OrderStatusStepper] steps.
  String get shortLabel => switch (this) {
    FulfillmentStatus.received => 'Placed',
    FulfillmentStatus.packed => 'Progress',
    FulfillmentStatus.onWay => 'On way',
    FulfillmentStatus.delivered => 'Delivered',
    FulfillmentStatus.cancelled => 'Cancelled',
    FulfillmentStatus.outOfStock => 'No stock',
  };
}

enum PaymentChipStatus { pending, paid, failed, codPending, refunded }

extension PaymentChipStatusX on PaymentChipStatus {
  String get label => switch (this) {
    PaymentChipStatus.pending => 'Pending',
    PaymentChipStatus.paid => 'Paid',
    PaymentChipStatus.failed => 'Failed',
    PaymentChipStatus.codPending => 'COD pending',
    PaymentChipStatus.refunded => 'Refunded',
  };
}

class OrderSummary {
  const OrderSummary({
    required this.id,
    required this.orderNumber,
    required this.dateLabel,
    required this.fulfillment,
    required this.payment,
    required this.itemCount,
    required this.grandTotal,
    required this.tab,
  });

  final String id;

  /// e.g. `#ND-982341`.
  final String orderNumber;

  /// e.g. `24 Oct 2023`.
  final String dateLabel;
  final FulfillmentStatus fulfillment;
  final PaymentChipStatus payment;
  final int itemCount;
  final num grandTotal;
  final OrderListTab tab;
}

class OrderLineItem {
  const OrderLineItem({
    required this.name,
    required this.qty,
    required this.unitPrice,
    this.productId,
    this.sku,
    this.compareAtPrice,
    this.imageAsset,
    this.isOutOfStock = false,
  });

  final String name;
  final String? productId;
  final String? sku;
  final int qty;
  final num unitPrice;
  final num? compareAtPrice;

  /// Network URL or bundled asset path for the line image.
  final String? imageAsset;
  final bool isOutOfStock;

  num get lineTotal => unitPrice * qty;

  OrderLineItem copyWith({String? imageAsset}) {
    return OrderLineItem(
      name: name,
      productId: productId,
      sku: sku,
      qty: qty,
      unitPrice: unitPrice,
      compareAtPrice: compareAtPrice,
      imageAsset: imageAsset ?? this.imageAsset,
      isOutOfStock: isOutOfStock,
    );
  }
}

class OrderTimelineEvent {
  const OrderTimelineEvent({
    required this.title,
    required this.timeLabel,
    this.isLatest = false,
  });

  final String title;
  final String timeLabel;
  final bool isLatest;
}

class OrderDetail {
  const OrderDetail({
    required this.id,
    required this.orderNumber,
    required this.placedAtLabel,
    required this.fulfillment,
    required this.payment,
    required this.paymentMethodLabel,
    required this.paymentMethodApi,
    required this.isOnlinePayment,
    required this.isJazzCash,
    required this.items,
    required this.deliveryName,
    required this.deliveryAddress,
    required this.subtotal,
    required this.deliveryFee,
    required this.tax,
    required this.grandTotal,
    this.taxPercent = 0,
    this.refundDue = 0,
    required this.timeline,
    required this.canCancel,
    this.discountAmount = 0,
    this.pointsEarned = 0,
    this.pointsRedeemed = 0,
    this.giftName,
    this.cancellationDeadline,
    this.cancelCountdownLabel = '',
  });

  final String id;
  final String orderNumber;

  /// e.g. `24 Oct, 2023 • 10:30 AM`.
  final String placedAtLabel;
  final FulfillmentStatus fulfillment;
  final PaymentChipStatus payment;

  /// e.g. `COD` / `JazzCash` / `Easypaisa`.
  final String paymentMethodLabel;

  /// API value: `cod` / `jazzcash` / `easypaisa`.
  final String paymentMethodApi;

  /// True when payment method is JazzCash/Easypaisa (vs COD).
  final bool isOnlinePayment;

  /// When [isOnlinePayment], true = JazzCash, false = Easypaisa.
  final bool isJazzCash;
  final List<OrderLineItem> items;

  /// e.g. `Main Shop`.
  final String deliveryName;
  final String deliveryAddress;
  final num subtotal;

  /// `0` renders as `Free`.
  final num deliveryFee;
  final num discountAmount;

  /// What the order holds now; 0 until delivered.
  final int pointsEarned;

  /// Kept on cancelled orders although the points were returned.
  final int pointsRedeemed;
  final String? giftName;
  final num tax;
  final num taxPercent;
  final num grandTotal;
  final num refundDue;
  final List<OrderTimelineEvent> timeline;
  final bool canCancel;
  final DateTime? cancellationDeadline;

  /// e.g. `04:52` (live countdown prefix added in UI).
  final String cancelCountdownLabel;

  bool get canPayNow =>
      isOnlinePayment &&
      fulfillment != FulfillmentStatus.cancelled &&
      fulfillment != FulfillmentStatus.outOfStock &&
      (payment == PaymentChipStatus.pending ||
          payment == PaymentChipStatus.failed);

  int? get numericId => int.tryParse(id);

  OrderDetail copyWith({List<OrderLineItem>? items}) {
    return OrderDetail(
      id: id,
      orderNumber: orderNumber,
      placedAtLabel: placedAtLabel,
      fulfillment: fulfillment,
      payment: payment,
      paymentMethodLabel: paymentMethodLabel,
      paymentMethodApi: paymentMethodApi,
      isOnlinePayment: isOnlinePayment,
      isJazzCash: isJazzCash,
      items: items ?? this.items,
      deliveryName: deliveryName,
      deliveryAddress: deliveryAddress,
      subtotal: subtotal,
      deliveryFee: deliveryFee,
      discountAmount: discountAmount,
      pointsEarned: pointsEarned,
      pointsRedeemed: pointsRedeemed,
      giftName: giftName,
      tax: tax,
      taxPercent: taxPercent,
      grandTotal: grandTotal,
      refundDue: refundDue,
      timeline: timeline,
      canCancel: canCancel,
      cancellationDeadline: cancellationDeadline,
      cancelCountdownLabel: cancelCountdownLabel,
    );
  }
}
