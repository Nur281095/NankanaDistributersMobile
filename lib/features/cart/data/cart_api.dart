import '../../../core/config/app_config.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../models/cart_models.dart';
import 'cart_mock_data.dart';

/// Authenticated cart endpoints — `GET/POST/PATCH/DELETE /api/v1/cart…`.
class CartApi {
  CartApi({required ApiClient client, required AppConfig config})
    : _client = client,
      _config = config;

  final ApiClient _client;
  final AppConfig _config;

  Future<CartSnapshot> fetchCart() async {
    final response = await _client.get<CartSnapshot>(
      ApiEndpoints.cart,
      fromData: _mapCart,
    );
    return response.data;
  }

  Future<CartSnapshot> addItem({
    required String productId,
    required int quantity,
  }) async {
    final response = await _client.post<CartSnapshot>(
      ApiEndpoints.cartItems,
      data: {'product_id': _requireId(productId), 'quantity': quantity},
      fromData: _mapCart,
    );
    return response.data;
  }

  Future<CartSnapshot> updateItem({
    required String cartItemId,
    required int quantity,
  }) async {
    final response = await _client.patch<CartSnapshot>(
      ApiEndpoints.cartItem(_requireId(cartItemId)),
      data: {'quantity': quantity},
      fromData: _mapCart,
    );
    return response.data;
  }

  Future<CartSnapshot> removeItem(String cartItemId) async {
    final response = await _client.delete<CartSnapshot>(
      ApiEndpoints.cartItem(_requireId(cartItemId)),
      fromData: _mapCart,
    );
    return response.data;
  }

  Future<CartSnapshot> clearCart() async {
    final response = await _client.delete<CartSnapshot>(
      ApiEndpoints.cart,
      fromData: _mapCart,
    );
    return response.data;
  }

  CartSnapshot _mapCart(Object? raw) {
    if (raw is! Map) {
      throw FormatException('Expected cart object, got ${raw.runtimeType}');
    }
    final json = Map<String, dynamic>.from(raw);
    final itemsRaw = json['items'];
    final items = itemsRaw is List
        ? itemsRaw
              .whereType<Map>()
              .map((item) => _mapLine(Map<String, dynamic>.from(item)))
              .toList()
        : <CartLine>[];

    return CartSnapshot(
      id: '${_asIntOrNull(json['id']) ?? ''}',
      items: items,
      subtotal: _asDouble(json['subtotal']),
      deliveryCharges: _asDouble(json['delivery_charges']),
      taxPercent: _asDouble(json['tax_percent']),
      taxAmount: _asDouble(json['tax_amount']),
      grandTotal: _asDouble(json['grand_total']),
      freeDeliveryApplied: json['free_delivery_applied'] == true,
      freeDeliveryMinAmount: _asDouble(
        json['free_delivery_min_amount'] ?? CartMockData.freeDeliveryMinAmount,
      ),
    );
  }

  CartLine _mapLine(Map<String, dynamic> json) {
    final product = json['product'];
    final productMap = product is Map
        ? Map<String, dynamic>.from(product)
        : null;

    final productId = '${_asIntOrNull(json['product_id']) ?? ''}';
    final name = productMap?['name'] as String? ?? 'Product';
    final unit = productMap?['unit'] as String? ?? 'unit';
    final sku = productMap?['sku_code'] as String?;
    final image = _config.storageUrl(productMap?['image'] as String?);
    final stockQty = _asIntOrNull(productMap?['stock_quantity']) ?? 0;
    final inStock = productMap?['in_stock'] as bool? ?? stockQty > 0;
    final quantity = _asIntOrNull(json['quantity']) ?? 0;
    final unitPrice = _asDouble(json['price']);
    final rawItemsPerCarton = _asIntOrNull(productMap?['items_per_carton']);
    final itemsPerCarton = rawItemsPerCarton != null && rawItemsPerCarton >= 2
        ? rawItemsPerCarton
        : null;
    final rawPackLabel = (productMap?['pack_label'] as String?)?.trim();

    return CartLine(
      id: '${_asIntOrNull(json['id']) ?? ''}',
      productId: productId,
      name: name,
      unitPrice: unitPrice,
      originalUnitPrice: json['original_unit_price'] == null
          ? null
          : _asDouble(json['original_unit_price']),
      quantity: quantity,
      imageAsset: image,
      unitLabel: unit,
      sku: sku,
      status: _lineStatus(
        inStock: inStock,
        stockQuantity: stockQty,
        quantity: quantity,
      ),
      availableStock: stockQty,
      itemsPerCarton: itemsPerCarton,
      packLabel: itemsPerCarton == null || rawPackLabel?.isNotEmpty != true
          ? (itemsPerCarton == null ? null : 'Carton')
          : rawPackLabel,
    );
  }

  static CartLineStatus _lineStatus({
    required bool inStock,
    required int stockQuantity,
    required int quantity,
  }) {
    if (!inStock || stockQuantity <= 0) return CartLineStatus.unavailable;
    if (quantity > stockQuantity) return CartLineStatus.limitedStock;
    return CartLineStatus.ok;
  }

  static int _requireId(String raw) {
    final id = int.tryParse(raw.trim());
    if (id == null) {
      throw FormatException('Invalid cart id: $raw');
    }
    return id;
  }

  static double _asDouble(Object? value) {
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0;
    return 0;
  }

  static int? _asIntOrNull(Object? value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }
}

/// Server cart payload mapped for the UI controller.
class CartSnapshot {
  const CartSnapshot({
    required this.id,
    required this.items,
    required this.subtotal,
    required this.deliveryCharges,
    required this.grandTotal,
    required this.freeDeliveryApplied,
    required this.freeDeliveryMinAmount,
    this.taxPercent = 0,
    this.taxAmount = 0,
  });

  final String id;
  final List<CartLine> items;
  final double subtotal;
  final double deliveryCharges;
  final double taxPercent;
  final double taxAmount;
  final double grandTotal;
  final bool freeDeliveryApplied;
  final double freeDeliveryMinAmount;
}
