import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../../../core/network/network_providers.dart';

/// Payload of `POST /api/v1/auth/phone-verification`.
class PhoneVerificationCode {
  const PhoneVerificationCode({required this.waUrl, this.expiresAt});

  /// Opens WhatsApp with the code message ready to send.
  final String waUrl;
  final DateTime? expiresAt;

  factory PhoneVerificationCode.fromJson(Map<String, dynamic> json) {
    return PhoneVerificationCode(
      waUrl: json['wa_url'] as String? ?? '',
      expiresAt: DateTime.tryParse(json['expires_at'] as String? ?? ''),
    );
  }
}

/// Payload of `GET /api/v1/auth/phone-verification`.
class PhoneVerificationStatus {
  const PhoneVerificationStatus({
    required this.verified,
    this.verifiedAt,
    this.failureReason,
  });

  final bool verified;
  final DateTime? verifiedAt;

  /// `expired`, `sender_missing`, `sender_mismatch` or null.
  final String? failureReason;

  factory PhoneVerificationStatus.fromJson(Map<String, dynamic> json) {
    return PhoneVerificationStatus(
      verified: json['verified'] == true,
      verifiedAt: DateTime.tryParse(json['verified_at'] as String? ?? ''),
      failureReason: json['failure_reason'] as String?,
    );
  }
}

/// Authenticated WhatsApp phone verification API.
class PhoneVerificationApi {
  PhoneVerificationApi(this._client);

  final ApiClient _client;

  Future<PhoneVerificationCode> requestCode() async {
    final response = await _client.post<PhoneVerificationCode>(
      ApiEndpoints.phoneVerification,
      fromData: (raw) => PhoneVerificationCode.fromJson(_asMap(raw)),
    );
    return response.data;
  }

  Future<PhoneVerificationStatus> status() async {
    final response = await _client.get<PhoneVerificationStatus>(
      ApiEndpoints.phoneVerification,
      fromData: (raw) => PhoneVerificationStatus.fromJson(_asMap(raw)),
    );
    return response.data;
  }

  static Map<String, dynamic> _asMap(Object? raw) {
    if (raw is! Map) {
      throw FormatException(
        'Expected phone verification object, got ${raw.runtimeType}',
      );
    }
    return Map<String, dynamic>.from(raw);
  }
}

final phoneVerificationApiProvider = Provider<PhoneVerificationApi>((ref) {
  return PhoneVerificationApi(ref.watch(apiClientProvider));
});
