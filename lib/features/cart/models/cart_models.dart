/// Cart domain models for Phase 4 (filled / empty / stock-error UI).
library;

/// `notAdded`: a guest line the server cart has not accepted yet.
enum CartLineStatus { ok, limitedStock, unavailable, notAdded }

/// Demo scenarios for Cart tab QA (Account preview actions).
enum CartDemoMode { empty, filled, stockErrors }

class CartLine {
  const CartLine({
    required this.id,
    required this.productId,
    required this.name,
    required this.unitPrice,
    required this.quantity,
    required this.imageAsset,
    this.originalUnitPrice,
    this.unitLabel = 'unit',
    this.sku,
    this.status = CartLineStatus.ok,
    this.availableStock,
    this.itemsPerCarton,
    this.packLabel,
  });

  final String id;
  final String productId;
  final String name;
  final double unitPrice;
  final double? originalUnitPrice;
  final int quantity;
  final String imageAsset;
  final String unitLabel;
  final String? sku;
  final CartLineStatus status;
  final int? availableStock;
  final int? itemsPerCarton;
  final String? packLabel;

  double get lineTotal => unitPrice * quantity;

  bool get isUnavailable => status == CartLineStatus.unavailable;

  bool get isNotAdded => status == CartLineStatus.notAdded;

  /// Anything that must be fixed or removed before checkout.
  bool get hasStockIssue => status != CartLineStatus.ok;

  bool get hasPackOption => itemsPerCarton != null && itemsPerCarton! >= 2;

  String get effectivePackLabel {
    final label = packLabel?.trim();
    return label == null || label.isEmpty ? 'Carton' : label;
  }

  CartLine copyWith({
    String? id,
    String? productId,
    String? name,
    double? unitPrice,
    double? originalUnitPrice,
    int? quantity,
    String? imageAsset,
    String? unitLabel,
    String? sku,
    CartLineStatus? status,
    int? availableStock,
    int? itemsPerCarton,
    String? packLabel,
    bool clearOriginalUnitPrice = false,
    bool clearAvailableStock = false,
    bool clearPacking = false,
  }) {
    return CartLine(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      name: name ?? this.name,
      unitPrice: unitPrice ?? this.unitPrice,
      originalUnitPrice: clearOriginalUnitPrice
          ? null
          : (originalUnitPrice ?? this.originalUnitPrice),
      quantity: quantity ?? this.quantity,
      imageAsset: imageAsset ?? this.imageAsset,
      unitLabel: unitLabel ?? this.unitLabel,
      sku: sku ?? this.sku,
      status: status ?? this.status,
      availableStock: clearAvailableStock
          ? null
          : (availableStock ?? this.availableStock),
      itemsPerCarton: clearPacking
          ? null
          : (itemsPerCarton ?? this.itemsPerCarton),
      packLabel: clearPacking ? null : (packLabel ?? this.packLabel),
    );
  }
}

/// Half-up to 2 decimal places, matching backend order tax rounding.
double roundMoney(num amount) {
  final negative = amount < 0;
  final rounded = double.parse(amount.abs().toStringAsFixed(2));
  return negative ? -rounded : rounded;
}

/// `0.50` → `0.5`, `1.00` → `1`, `0.25` → `0.25`.
String formatTaxPercent(num percent) {
  var fixed = percent.toStringAsFixed(2);
  fixed = fixed.replaceFirst(RegExp(r'0+$'), '');
  fixed = fixed.replaceFirst(RegExp(r'\.$'), '');
  return fixed;
}

/// Formats amounts like Figma: `Rs 2,450` or `Rs 2,450.00`.
String formatRs(num amount, {bool withDecimals = false}) {
  final value = amount.toDouble();
  final fixed = withDecimals
      ? value.toStringAsFixed(2)
      : value.round().toString();
  final parts = fixed.split('.');
  final whole = parts[0].replaceAllMapped(
    RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
    (m) => '${m[1]},',
  );
  if (withDecimals && parts.length > 1) {
    return 'Rs $whole.${parts[1]}';
  }
  return 'Rs $whole';
}

/// Parses labels like `Rs 2,450` / `PKR 1,950` into a double.
double parsePriceLabel(String label) {
  final cleaned = label.replaceAll(RegExp(r'[^\d.]'), '');
  return double.tryParse(cleaned) ?? 0;
}
