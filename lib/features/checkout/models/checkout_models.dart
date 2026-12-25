/// Checkout & payment models for Phase 5 UI shell.
library;

enum CheckoutStep { delivery, payment, review }

enum PaymentMethod { cod, jazzcash, easypaisa }

extension PaymentMethodX on PaymentMethod {
  String get apiValue => switch (this) {
    PaymentMethod.cod => 'cod',
    PaymentMethod.jazzcash => 'jazzcash',
    PaymentMethod.easypaisa => 'easypaisa',
  };

  String get label => switch (this) {
    PaymentMethod.cod => 'Cash on Delivery',
    PaymentMethod.jazzcash => 'JazzCash',
    PaymentMethod.easypaisa => 'Easypaisa',
  };

  String get helper => switch (this) {
    PaymentMethod.cod => 'Pay when your order arrives',
    PaymentMethod.jazzcash ||
    PaymentMethod.easypaisa => 'Pay securely on the next screen',
  };

  bool get isOnline => this != PaymentMethod.cod;

  static PaymentMethod? tryParse(String? value) {
    return switch (value?.toLowerCase()) {
      'cod' => PaymentMethod.cod,
      'jazzcash' => PaymentMethod.jazzcash,
      'easypaisa' => PaymentMethod.easypaisa,
      _ => null,
    };
  }
}

class CheckoutAddress {
  const CheckoutAddress({
    required this.id,
    required this.label,
    required this.attention,
    required this.lines,
    required this.phone,
    this.isDefault = false,
  });

  final String id;
  final String label;
  final String attention;
  final List<String> lines;
  final String phone;
  final bool isDefault;

  String get fullAddress => lines.join(', ');
}

class GuestDeliveryForm {
  String fullName = '';
  String phone = '';
  String email = '';
  String street = '';
  String city = '';
  String area = '';

  bool get isValid =>
      fullName.trim().isNotEmpty &&
      phone.trim().length >= 10 &&
      street.trim().isNotEmpty;
}

/// Maps a saved address book entry into the checkout address card model.
CheckoutAddress checkoutAddressFromSaved({
  required String id,
  required String label,
  required String contactName,
  required String street,
  required String city,
  required String area,
  required String phone,
  bool isDefault = false,
}) {
  final location = [
    if (area.trim().isNotEmpty) area.trim(),
    if (city.trim().isNotEmpty) city.trim(),
  ].join(', ');
  return CheckoutAddress(
    id: id,
    label: label,
    attention: 'Attn: $contactName',
    lines: [street.trim(), if (location.isNotEmpty) location],
    phone: phone,
    isDefault: isDefault,
  );
}

class CheckoutReviewLine {
  const CheckoutReviewLine({
    required this.name,
    required this.quantity,
    required this.unitPrice,
    required this.imageAsset,
    this.productId,
    this.originalUnitPrice,
  });

  final String name;
  final int quantity;
  final double unitPrice;
  final double? originalUnitPrice;
  final String imageAsset;
  final String? productId;

  double get lineTotal => unitPrice * quantity;
}

class CheckoutTotals {
  const CheckoutTotals({
    required this.subtotal,
    required this.delivery,
    required this.grandTotal,
    this.tax = 0,
    this.taxPercent = 0,
    this.freeDelivery = false,
    this.minOrderAmount = 2000,
  });

  final double subtotal;
  final double delivery;

  /// Order tax added on top of items and delivery.
  final double tax;

  /// Rate used for [tax], e.g. `0.5` for half a percent.
  final double taxPercent;
  final double grandTotal;
  final bool freeDelivery;
  final double minOrderAmount;

  bool get minOrderMet => subtotal >= minOrderAmount;
}
