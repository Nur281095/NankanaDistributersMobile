import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../../../core/network/network_providers.dart';

/// Payload of `GET /api/v1/shop-verification`.
class ShopVerification {
  const ShopVerification({
    required this.status,
    this.reason,
    this.shopName,
    this.submittedAt,
  });

  final String status;
  final String? reason;
  final String? shopName;
  final DateTime? submittedAt;

  factory ShopVerification.fromJson(Map<String, dynamic> json) {
    return ShopVerification(
      status: json['status'] as String? ?? 'unverified',
      reason: json['reason'] as String?,
      shopName: json['shop_name'] as String?,
      submittedAt: DateTime.tryParse(json['submitted_at'] as String? ?? ''),
    );
  }
}

/// Authenticated shop verification API.
class ShopVerificationApi {
  ShopVerificationApi(this._client);

  final ApiClient _client;

  Future<ShopVerification> status() async {
    final response = await _client.get<ShopVerification>(
      ApiEndpoints.shopVerification,
      fromData: (raw) {
        if (raw is! Map) {
          throw FormatException(
            'Expected shop verification object, got ${raw.runtimeType}',
          );
        }
        return ShopVerification.fromJson(Map<String, dynamic>.from(raw));
      },
    );
    return response.data;
  }

  /// [filename] must end in jpg, jpeg or png; the server limit is 5MB.
  Future<void> submit({
    required String shopName,
    required Uint8List photoBytes,
    required String filename,
    required double latitude,
    required double longitude,
    required double gpsAccuracyMeters,
    required DateTime capturedAt,
  }) async {
    await _client.post<void>(
      ApiEndpoints.shopVerification,
      data: FormData.fromMap({
        'shop_name': shopName.trim(),
        'photo': MultipartFile.fromBytes(photoBytes, filename: filename),
        'latitude': latitude,
        'longitude': longitude,
        'gps_accuracy_m': gpsAccuracyMeters,
        'captured_at': capturedAt.toUtc().toIso8601String(),
      }),
      options: Options(contentType: 'multipart/form-data'),
      fromData: (_) {},
    );
  }
}

final shopVerificationApiProvider = Provider<ShopVerificationApi>((ref) {
  return ShopVerificationApi(ref.watch(apiClientProvider));
});
