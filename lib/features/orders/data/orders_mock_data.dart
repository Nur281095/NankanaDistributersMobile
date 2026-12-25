import '../models/order_models.dart';

/// Phase 6 mock orders data — mirrors the Figma order list / detail frames.
abstract final class OrdersMockData {
  static const _catalog = 'assets/images/catalog';
  static const _home = 'assets/images/home';

  static const List<OrderSummary> current = [
    OrderSummary(
      id: 'ND-982341',
      orderNumber: '#ND-982341',
      dateLabel: '24 Oct 2023',
      fulfillment: FulfillmentStatus.packed,
      payment: PaymentChipStatus.paid,
      itemCount: 3,
      grandTotal: 34220,
      tab: OrderListTab.current,
    ),
    OrderSummary(
      id: 'ND-982340',
      orderNumber: '#ND-982340',
      dateLabel: '23 Oct 2023',
      fulfillment: FulfillmentStatus.onWay,
      payment: PaymentChipStatus.paid,
      itemCount: 12,
      grandTotal: 112500,
      tab: OrderListTab.current,
    ),
    OrderSummary(
      id: 'ND-982335',
      orderNumber: '#ND-982335',
      dateLabel: '21 Oct 2023',
      fulfillment: FulfillmentStatus.packed,
      payment: PaymentChipStatus.pending,
      itemCount: 5,
      grandTotal: 18900,
      tab: OrderListTab.current,
    ),
  ];

  static const List<OrderSummary> delivered = [
    OrderSummary(
      id: 'ND-982298',
      orderNumber: '#ND-982298',
      dateLabel: '12 Oct 2023',
      fulfillment: FulfillmentStatus.delivered,
      payment: PaymentChipStatus.paid,
      itemCount: 8,
      grandTotal: 64750,
      tab: OrderListTab.delivered,
    ),
    OrderSummary(
      id: 'ND-982271',
      orderNumber: '#ND-982271',
      dateLabel: '3 Oct 2023',
      fulfillment: FulfillmentStatus.delivered,
      payment: PaymentChipStatus.paid,
      itemCount: 2,
      grandTotal: 7460,
      tab: OrderListTab.delivered,
    ),
  ];

  static const List<OrderSummary> cancelled = [];

  static const Map<String, OrderDetail> _details = {
    'ND-982341': OrderDetail(
      id: 'ND-982341',
      orderNumber: '#ND-982341',
      placedAtLabel: '24 Oct, 2023 • 10:30 AM',
      fulfillment: FulfillmentStatus.packed,
      payment: PaymentChipStatus.paid,
      paymentMethodLabel: 'Easypaisa',
      paymentMethodApi: 'easypaisa',
      isOnlinePayment: true,
      isJazzCash: false,
      items: [
        OrderLineItem(
          name: 'Nido Fortified Milk Powder, 900g',
          sku: 'NL-NIDO-900',
          qty: 6,
          unitPrice: 1450,
          imageAsset: '$_home/product_nido.jpg',
        ),
        OrderLineItem(
          name: 'Pepsi Cola, 1.5L (Pack of 6)',
          sku: 'PC-PEPSI-1500-6',
          qty: 4,
          unitPrice: 3620,
          imageAsset: '$_home/product_pepsi.jpg',
        ),
        OrderLineItem(
          name: 'Nankana Glucose Biscuits, 76g (Pack of 24)',
          sku: 'NK-GLU-76-24',
          qty: 3,
          unitPrice: 2380,
          imageAsset: '$_catalog/product_detergent.jpg',
        ),
      ],
      deliveryName: 'Main Shop',
      deliveryAddress: 'Shop 12, Rehmat Plaza, Nankana Sahib, Punjab',
      subtotal: 32830,
      deliveryFee: 0,
      tax: 1390,
      grandTotal: 34220,
      timeline: [
        OrderTimelineEvent(
          title: 'Packed',
          timeLabel: '24 Oct, 11:45 AM',
          isLatest: true,
        ),
        OrderTimelineEvent(
          title: 'Order Received',
          timeLabel: '24 Oct, 10:30 AM',
        ),
      ],
      canCancel: true,
      cancelCountdownLabel: '04:52',
    ),
    'ND-982340': OrderDetail(
      id: 'ND-982340',
      orderNumber: '#ND-982340',
      placedAtLabel: '23 Oct, 2023 • 09:05 AM',
      fulfillment: FulfillmentStatus.onWay,
      payment: PaymentChipStatus.paid,
      paymentMethodLabel: 'JazzCash',
      paymentMethodApi: 'jazzcash',
      isOnlinePayment: true,
      isJazzCash: true,
      items: [
        OrderLineItem(
          name: 'Nido Fortified Milk Powder, 900g',
          sku: 'NL-NIDO-900',
          qty: 12,
          unitPrice: 1450,
          imageAsset: '$_home/product_nido.jpg',
        ),
        OrderLineItem(
          name: 'Pepsi Cola, 1.5L (Pack of 6)',
          sku: 'PC-PEPSI-1500-6',
          qty: 12,
          unitPrice: 3620,
          imageAsset: '$_home/product_pepsi.jpg',
        ),
      ],
      deliveryName: 'Main Shop',
      deliveryAddress: 'Shop 12, Rehmat Plaza, Nankana Sahib, Punjab',
      subtotal: 108120,
      deliveryFee: 0,
      tax: 4380,
      grandTotal: 112500,
      timeline: [
        OrderTimelineEvent(
          title: 'On the way',
          timeLabel: '23 Oct, 02:15 PM',
          isLatest: true,
        ),
        OrderTimelineEvent(title: 'Packed', timeLabel: '23 Oct, 11:00 AM'),
        OrderTimelineEvent(
          title: 'Order Received',
          timeLabel: '23 Oct, 09:05 AM',
        ),
      ],
      canCancel: false,
    ),
    'ND-982335': OrderDetail(
      id: 'ND-982335',
      orderNumber: '#ND-982335',
      placedAtLabel: '21 Oct, 2023 • 04:40 PM',
      fulfillment: FulfillmentStatus.packed,
      payment: PaymentChipStatus.pending,
      paymentMethodLabel: 'Cash on Delivery',
      paymentMethodApi: 'cod',
      isOnlinePayment: false,
      isJazzCash: false,
      items: [
        OrderLineItem(
          name: 'Nankana Glucose Biscuits, 76g (Pack of 24)',
          sku: 'NK-GLU-76-24',
          qty: 5,
          unitPrice: 2380,
          imageAsset: '$_catalog/product_detergent.jpg',
        ),
      ],
      deliveryName: 'Main Shop',
      deliveryAddress: 'Shop 12, Rehmat Plaza, Nankana Sahib, Punjab',
      subtotal: 11900,
      deliveryFee: 250,
      tax: 6750,
      grandTotal: 18900,
      timeline: [
        OrderTimelineEvent(
          title: 'Packed',
          timeLabel: '21 Oct, 06:10 PM',
          isLatest: true,
        ),
        OrderTimelineEvent(
          title: 'Order Received',
          timeLabel: '21 Oct, 04:40 PM',
        ),
      ],
      canCancel: true,
      cancelCountdownLabel: '00:00',
    ),
    'ND-982298': OrderDetail(
      id: 'ND-982298',
      orderNumber: '#ND-982298',
      placedAtLabel: '12 Oct, 2023 • 01:20 PM',
      fulfillment: FulfillmentStatus.delivered,
      payment: PaymentChipStatus.paid,
      paymentMethodLabel: 'Easypaisa',
      paymentMethodApi: 'easypaisa',
      isOnlinePayment: true,
      isJazzCash: false,
      items: [
        OrderLineItem(
          name: 'Pepsi Cola, 1.5L (Pack of 6)',
          sku: 'PC-PEPSI-1500-6',
          qty: 8,
          unitPrice: 3620,
          imageAsset: '$_home/product_pepsi.jpg',
        ),
      ],
      deliveryName: 'Main Shop',
      deliveryAddress: 'Shop 12, Rehmat Plaza, Nankana Sahib, Punjab',
      subtotal: 62480,
      deliveryFee: 0,
      tax: 2270,
      grandTotal: 64750,
      timeline: [
        OrderTimelineEvent(
          title: 'Delivered',
          timeLabel: '13 Oct, 10:05 AM',
          isLatest: true,
        ),
        OrderTimelineEvent(title: 'On the way', timeLabel: '12 Oct, 05:30 PM'),
        OrderTimelineEvent(title: 'Packed', timeLabel: '12 Oct, 02:40 PM'),
        OrderTimelineEvent(
          title: 'Order Received',
          timeLabel: '12 Oct, 01:20 PM',
        ),
      ],
      canCancel: false,
    ),
  };

  static OrderDetail? detailById(String id) {
    final key = id.startsWith('#') ? id.substring(1) : id;
    return _details[key];
  }

  static List<OrderSummary> forTab(OrderListTab tab) => switch (tab) {
        OrderListTab.current => current,
        OrderListTab.delivered => delivered,
        OrderListTab.cancelled => cancelled,
      };
}
