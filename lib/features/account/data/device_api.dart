import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';

/// Push device token registration — `POST/DELETE /devices/token`.
class DeviceApi {
  DeviceApi(this._client);

  final ApiClient _client;

  Future<DeviceTokenRecord> register({
    required String token,
    required String platform,
  }) async {
    final response = await _client.post<DeviceTokenRecord>(
      ApiEndpoints.devicesToken,
      data: {
        'token': token,
        'platform': platform,
      },
      fromData: (raw) {
        if (raw is! Map) {
          throw FormatException(
            'Expected device token object, got ${raw.runtimeType}',
          );
        }
        return DeviceTokenRecord.fromJson(Map<String, dynamic>.from(raw));
      },
    );
    return response.data;
  }

  Future<void> unregister({required String token}) async {
    await _client.delete<Object?>(
      ApiEndpoints.devicesToken,
      data: {'token': token},
      fromData: (raw) => raw,
    );
  }
}

class DeviceTokenRecord {
  const DeviceTokenRecord({
    required this.id,
    required this.platform,
    required this.status,
  });

  final int id;
  final String platform;
  final String status;

  factory DeviceTokenRecord.fromJson(Map<String, dynamic> json) {
    return DeviceTokenRecord(
      id: (json['id'] as num?)?.toInt() ?? 0,
      platform: json['platform'] as String? ?? '',
      status: json['status'] as String? ?? 'active',
    );
  }
}
