import '../../../core/config/app_config.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../models/checkout_models.dart';

/// Public checkout endpoints — summary + place-order (auth optional via Bearer).
class CheckoutApi {
  CheckoutApi(this._client, {AppConfig? config}) : _config = config;

  final ApiClient _client;
  final AppConfig? _config;

  Future<CheckoutSummary> fetchSummary(CheckoutRequest request) async {
    final response = await _client.post<CheckoutSummary>(
      ApiEndpoints.checkoutSummary,
      data: request.toJson(),
      fromData: (raw) {
        if (raw is! Map) {
          throw FormatException(
            'Expected checkout summary object, got ${raw.runtimeType}',
          );
        }
        return CheckoutSummary.fromJson(
          Map<String, dynamic>.from(raw),
          storageUrl: _config?.storageUrl,
        );
      },
    );
    return response.data;
  }

  Future<PlacedOrder> placeOrder(CheckoutRequest request) async {
    final response = await _client.post<PlacedOrder>(
      ApiEndpoints.checkoutPlaceOrder,
      data: request.toJson(),
      fromData: (raw) {
        if (raw is! Map) {
          throw FormatException(
            'Expected order object, got ${raw.runtimeType}',
          );
        }
        return PlacedOrder.fromJson(Map<String, dynamic>.from(raw));
      },
    );
    return response.data;
  }
}

/// Payload for summary / place-order (auth vs guest shapes).
class CheckoutRequest {
  const CheckoutRequest.authenticated({
    required this.paymentMethod,
    this.addressId,
    this.name,
    this.phone,
    this.address,
    this.city,
    this.area,
    this.notes,
    this.redeem = const RedeemChoice.none(),
  }) : email = null,
       items = null;

  const CheckoutRequest.guest({
    required this.paymentMethod,
    required this.name,
    required this.phone,
    required this.address,
    required this.items,
    this.email,
    this.city,
    this.area,
    this.notes,
  }) : addressId = null,
       redeem = const RedeemChoice.none();

  final PaymentMethod paymentMethod;
  final String? addressId;
  final String? name;
  final String? phone;
  final String? email;
  final String? address;
  final String? city;
  final String? area;
  final String? notes;
  final List<CheckoutGuestItem>? items;
  final RedeemChoice redeem;

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{
      'payment_method': paymentMethod.apiValue,
      if (notes != null && notes!.trim().isNotEmpty) 'notes': notes!.trim(),
      ...redeem.toJson(),
    };

    if (items != null) {
      json['name'] = name!.trim();
      json['phone'] = phone!.trim();
      json['address'] = address!.trim();
      if (email != null && email!.trim().isNotEmpty) {
        json['email'] = email!.trim();
      }
      if (city != null && city!.trim().isNotEmpty) json['city'] = city!.trim();
      if (area != null && area!.trim().isNotEmpty) json['area'] = area!.trim();
      json['items'] = [
        for (final item in items!)
          {'product_id': int.parse(item.productId), 'quantity': item.quantity},
      ];
      return json;
    }

    if (addressId != null && addressId!.isNotEmpty) {
      json['address_id'] = int.parse(addressId!);
    } else {
      json['name'] = name!.trim();
      json['phone'] = phone!.trim();
      json['address'] = address!.trim();
      if (city != null && city!.trim().isNotEmpty) json['city'] = city!.trim();
      if (area != null && area!.trim().isNotEmpty) json['area'] = area!.trim();
    }
    return json;
  }
}

class CheckoutGuestItem {
  const CheckoutGuestItem({required this.productId, required this.quantity});

  final String productId;
  final int quantity;
}

class CheckoutSummary {
  const CheckoutSummary({
    required this.totals,
    required this.items,
    required this.paymentMethod,
    this.deliveryName,
    this.deliveryPhone,
    this.deliveryAddress,
    this.deliveryCity,
    this.deliveryArea,
    this.loyalty,
  });

  final CheckoutTotals totals;
  final List<CheckoutReviewLine> items;
  final String paymentMethod;
  final String? deliveryName;
  final String? deliveryPhone;
  final String? deliveryAddress;
  final String? deliveryCity;
  final String? deliveryArea;
  final CheckoutLoyalty? loyalty;

  factory CheckoutSummary.fromJson(
    Map<String, dynamic> json, {
    String Function(String? path)? storageUrl,
  }) {
    final delivery = json['delivery'];
    final deliveryMap = delivery is Map
        ? Map<String, dynamic>.from(delivery)
        : null;
    final itemsRaw = json['items'];
    final items = itemsRaw is List
        ? itemsRaw.whereType<Map>().map((item) {
            final map = Map<String, dynamic>.from(item);
            final imagePath = map['image'] as String?;
            final image = storageUrl != null
                ? storageUrl(imagePath)
                : (imagePath ?? '');
            final productId = map['product_id'];
            return CheckoutReviewLine(
              productId: productId == null ? null : '$productId',
              name: map['product_name'] as String? ?? '',
              quantity: _asInt(map['quantity']),
              unitPrice: _asDouble(map['unit_price']),
              originalUnitPrice: map['original_unit_price'] == null
                  ? null
                  : _asDouble(map['original_unit_price']),
              imageAsset: image,
            );
          }).toList()
        : <CheckoutReviewLine>[];

    return CheckoutSummary(
      totals: CheckoutTotals(
        subtotal: _asDouble(json['subtotal']),
        delivery: _asDouble(json['delivery_charges']),
        discount: _asDouble(json['discount_amount']),
        tax: _asDouble(json['tax_amount']),
        taxPercent: _asDouble(json['tax_percent']),
        grandTotal: _asDouble(json['grand_total']),
        freeDelivery: json['free_delivery_applied'] as bool? ?? false,
        minOrderAmount: _asDouble(json['min_order_amount']),
      ),
      items: items,
      paymentMethod: json['payment_method'] as String? ?? 'cod',
      deliveryName: deliveryMap?['name'] as String?,
      deliveryPhone: deliveryMap?['phone'] as String?,
      deliveryAddress: deliveryMap?['address'] as String?,
      deliveryCity: deliveryMap?['city'] as String?,
      deliveryArea: deliveryMap?['area'] as String?,
      loyalty: _parseLoyalty(json['loyalty']),
    );
  }
}

CheckoutLoyalty? _parseLoyalty(Object? raw) {
  if (raw is! Map) return null;
  final gifts = raw['gifts'];
  return CheckoutLoyalty(
    enabled: raw['enabled'] == true,
    eligible: raw['eligible'] == true,
    balance: _asInt(raw['balance']),
    minRedeem: _asInt(raw['min_redeem']),
    maxDiscountPoints: _asInt(raw['max_discount_points']),
    willEarn: _asInt(raw['will_earn']),
    gifts: [
      if (gifts is List)
        for (final gift in gifts.whereType<Map>())
          CheckoutGift(
            id: _asInt(gift['id']),
            name: gift['name'] as String? ?? '',
            points: _asInt(gift['points']),
            affordable: gift['affordable'] == true,
          ),
    ],
  );
}

class PlacedOrder {
  const PlacedOrder({
    required this.id,
    required this.orderNumber,
    required this.grandTotal,
    required this.paymentMethod,
    required this.orderStatus,
    required this.paymentStatus,
  });

  final String id;
  final String orderNumber;
  final double grandTotal;
  final String paymentMethod;
  final String orderStatus;
  final String paymentStatus;

  factory PlacedOrder.fromJson(Map<String, dynamic> json) {
    return PlacedOrder(
      id: '${_asIntOrNull(json['id']) ?? json['id']}',
      orderNumber: json['order_number'] as String? ?? '',
      grandTotal: _asDouble(json['grand_total']),
      paymentMethod: json['payment_method'] as String? ?? 'cod',
      orderStatus: json['order_status'] as String? ?? '',
      paymentStatus: json['payment_status'] as String? ?? '',
    );
  }
}

double _asDouble(Object? value) {
  if (value is double) return value;
  if (value is int) return value.toDouble();
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? 0;
  return 0;
}

int _asInt(Object? value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value) ?? 0;
  return 0;
}

int? _asIntOrNull(Object? value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value);
  return null;
}
