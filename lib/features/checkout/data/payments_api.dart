import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../models/checkout_models.dart';

/// Online payment initiation — JazzCash / Easypaisa (auth required).
class PaymentsApi {
  PaymentsApi(this._client);

  final ApiClient _client;

  Future<PaymentInitiation> initiate({
    required int orderId,
    required PaymentMethod paymentMethod,
  }) async {
    if (!paymentMethod.isOnline) {
      throw ArgumentError.value(
        paymentMethod,
        'paymentMethod',
        'Only online methods can initiate payment',
      );
    }

    final response = await _client.post<PaymentInitiation>(
      ApiEndpoints.paymentsInitiate,
      data: {
        'order_id': orderId,
        'payment_method': paymentMethod.apiValue,
      },
      fromData: (raw) {
        if (raw is! Map) {
          throw FormatException(
            'Expected payment initiation object, got ${raw.runtimeType}',
          );
        }
        return PaymentInitiation.fromJson(Map<String, dynamic>.from(raw));
      },
    );
    return response.data;
  }
}

/// Gateway launch payload from `POST /payments/initiate`.
class PaymentInitiation {
  const PaymentInitiation({
    required this.gateway,
    required this.method,
    required this.actionUrl,
    required this.reference,
    required this.paymentId,
    required this.fields,
    this.redirectUrl,
    this.confirmUrl,
  });

  final String gateway;
  final String method;
  final String actionUrl;
  final String? redirectUrl;
  final String? confirmUrl;
  final String reference;
  final int paymentId;
  final Map<String, String> fields;

  bool get usesGetRedirect =>
      redirectUrl != null && redirectUrl!.isNotEmpty;

  factory PaymentInitiation.fromJson(Map<String, dynamic> json) {
    final rawFields = json['fields'];
    final fields = <String, String>{};
    if (rawFields is Map) {
      for (final entry in rawFields.entries) {
        fields['${entry.key}'] = '${entry.value ?? ''}';
      }
    }

    return PaymentInitiation(
      gateway: json['gateway'] as String? ?? '',
      method: (json['method'] as String? ?? 'POST').toUpperCase(),
      actionUrl: json['action_url'] as String? ?? '',
      redirectUrl: json['redirect_url'] as String?,
      confirmUrl: json['confirm_url'] as String?,
      reference: json['reference'] as String? ?? '',
      paymentId: (json['payment_id'] as num?)?.toInt() ?? 0,
      fields: fields,
    );
  }
}
