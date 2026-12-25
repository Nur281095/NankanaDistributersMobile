import '../../cart/data/cart_mock_data.dart';
import '../../cart/models/cart_models.dart';
import '../models/checkout_models.dart';

/// Phase 5 mock checkout data / provisional totals before summary API.
abstract final class CheckoutMockData {
  static const orderNumber = '#ND-982341';
  static const merchantName = 'Al Basit Traders';

  static const addresses = [
    CheckoutAddress(
      id: 'addr-1',
      label: 'Main Warehouse',
      attention: 'Attn: Procurement Team',
      lines: [
        'Unit 4, Wholesale Trading Estate',
        '123 Logistics Way',
        'Industrial District, City, 10001',
      ],
      phone: '+92 300 198472',
      isDefault: true,
    ),
    CheckoutAddress(
      id: 'addr-2',
      label: 'Secondary Storage Facility',
      attention: 'Attn: Receiving Dept',
      lines: [
        'Building B, North Park complex',
        '456 Distribution Drive',
        'Northside, City, 10005',
      ],
      phone: '+92 300 193341',
    ),
  ];

  static List<CheckoutReviewLine> linesFromCart(List<CartLine> cartItems) {
    final chargeable = cartItems
        .where((i) => i.status != CartLineStatus.unavailable)
        .toList();
    if (chargeable.isEmpty) {
      return const [
        CheckoutReviewLine(
          name: 'Premium Refined Cooking Oil, 15L',
          quantity: 10,
          unitPrice: 2450,
          imageAsset: 'assets/images/catalog/product_oil_detail.jpg',
        ),
        CheckoutReviewLine(
          name: 'Spring Mineral Water, 1L (Pack of 12)',
          quantity: 25,
          unitPrice: 180,
          imageAsset: 'assets/images/home/guest_water.jpg',
        ),
      ];
    }
    return [
      for (final item in chargeable)
        CheckoutReviewLine(
          productId: item.productId,
          name: item.name,
          quantity: item.quantity,
          unitPrice: item.unitPrice,
          imageAsset: item.imageAsset,
        ),
    ];
  }

  /// Provisional totals aligned with cart / settings rules.
  static CheckoutTotals totalsFor(
    List<CheckoutReviewLine> lines, {
    double freeDeliveryMinAmount = CartMockData.freeDeliveryMinAmount,
    double deliveryCharges = CartMockData.deliveryCharges,
    double taxPercent = CartMockData.taxPercent,
  }) {
    final subtotal = lines.fold<double>(0, (s, l) => s + l.lineTotal);
    final free = subtotal > 0 && subtotal >= freeDeliveryMinAmount;
    final delivery = subtotal <= 0
        ? 0.0
        : (free ? 0.0 : deliveryCharges);
    final tax = roundMoney((subtotal + delivery) * taxPercent / 100);
    return CheckoutTotals(
      subtotal: subtotal,
      delivery: delivery,
      tax: tax,
      taxPercent: taxPercent,
      grandTotal: roundMoney(subtotal + delivery + tax),
      freeDelivery: free,
    );
  }
}
