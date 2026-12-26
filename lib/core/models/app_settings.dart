/// Public app settings from `GET /api/v1/settings`.
class AppSettings {
  const AppSettings({
    required this.businessName,
    required this.currency,
    required this.freeDeliveryMinAmount,
    required this.deliveryCharges,
    required this.taxPercent,
    required this.minOrderAmount,
    required this.orderCancelLimitMinutes,
    required this.codEnabled,
    required this.jazzcashEnabled,
    required this.easypaisaEnabled,
    required this.supportPhone,
    required this.supportWhatsapp,
    required this.supportEmail,
    this.customerAreas = const [],
    this.shopVerificationRequired = false,
    this.deliveryAreaEnforced = false,
    this.phoneVerificationRequired = false,
  });

  final String businessName;
  final String currency;
  final double freeDeliveryMinAmount;
  final double deliveryCharges;

  /// Percent added on top of the order, e.g. `0.5` for half a percent.
  final double taxPercent;
  final double minOrderAmount;
  final int orderCancelLimitMinutes;
  final bool codEnabled;
  final bool jazzcashEnabled;
  final bool easypaisaEnabled;
  final String supportPhone;
  final String supportWhatsapp;
  final String supportEmail;
  final List<({String value, String label})> customerAreas;
  final bool shopVerificationRequired;
  final bool deliveryAreaEnforced;
  final bool phoneVerificationRequired;

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    return AppSettings(
      businessName: json['business_name'] as String? ?? 'Al Basit Traders',
      currency: json['currency'] as String? ?? 'PKR',
      // A missing threshold still uses 1000. A fee of 0 is a real "no delivery fee".
      freeDeliveryMinAmount: _positiveDouble(
        json['free_delivery_min_amount'],
        fallback: 1000,
      ),
      deliveryCharges: _asDouble(json['delivery_charges']),
      taxPercent: json.containsKey('tax_percent')
          ? _asDouble(json['tax_percent']).clamp(0, 100).toDouble()
          : 0.5,
      minOrderAmount: _asDouble(json['min_order_amount']),
      orderCancelLimitMinutes: _asInt(json['order_cancel_limit_minutes']),
      codEnabled: _asBool(json['cod_enabled'], fallback: true),
      jazzcashEnabled: _asBool(json['jazzcash_enabled']),
      easypaisaEnabled: _asBool(json['easypaisa_enabled']),
      supportPhone: json['support_phone'] as String? ?? '',
      supportWhatsapp: json['support_whatsapp'] as String? ?? '',
      supportEmail: json['support_email'] as String? ?? '',
      customerAreas: _parseCustomerAreas(json['customer_areas']),
      shopVerificationRequired: _asBool(json['shop_verification_required']),
      deliveryAreaEnforced: _asBool(json['delivery_area_enforced']),
      phoneVerificationRequired: _asBool(json['phone_verification_required']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'business_name': businessName,
      'currency': currency,
      'free_delivery_min_amount': freeDeliveryMinAmount,
      'delivery_charges': deliveryCharges,
      'tax_percent': taxPercent,
      'min_order_amount': minOrderAmount,
      'order_cancel_limit_minutes': orderCancelLimitMinutes,
      'cod_enabled': codEnabled,
      'jazzcash_enabled': jazzcashEnabled,
      'easypaisa_enabled': easypaisaEnabled,
      'support_phone': supportPhone,
      'support_whatsapp': supportWhatsapp,
      'support_email': supportEmail,
      'shop_verification_required': shopVerificationRequired,
      'delivery_area_enforced': deliveryAreaEnforced,
      'phone_verification_required': phoneVerificationRequired,
      'customer_areas': [
        for (final area in customerAreas)
          {'value': area.value, 'label': area.label},
      ],
    };
  }
}

List<({String value, String label})> _parseCustomerAreas(Object? raw) {
  if (raw is! List) return const [];
  return List.unmodifiable([
    for (final item in raw)
      if (item case {'value': String value, 'label': String label})
        (value: value, label: label),
  ]);
}

double _asDouble(Object? value) {
  if (value == null) return 0;
  if (value is double) return value;
  if (value is int) return value.toDouble();
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? 0;
  return 0;
}

double _positiveDouble(Object? value, {required double fallback}) {
  final parsed = _asDouble(value);
  return parsed > 0 ? parsed : fallback;
}

int _asInt(Object? value) {
  if (value == null) return 0;
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value) ?? 0;
  return 0;
}

bool _asBool(Object? value, {bool fallback = false}) {
  if (value == null) return fallback;
  if (value is bool) return value;
  if (value is num) return value != 0;
  if (value is String) {
    final normalized = value.toLowerCase().trim();
    if (normalized == '1' || normalized == 'true' || normalized == 'yes') {
      return true;
    }
    if (normalized == '0' || normalized == 'false' || normalized == 'no') {
      return false;
    }
  }
  return fallback;
}
