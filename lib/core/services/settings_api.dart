import '../models/app_settings.dart';
import '../network/api_client.dart';
import '../network/api_endpoints.dart';

/// `GET /api/v1/settings` — public bootstrap config.
class SettingsApi {
  SettingsApi(this._client);

  final ApiClient _client;

  Future<AppSettings> fetch() async {
    final response = await _client.get<AppSettings>(
      ApiEndpoints.settings,
      fromData: (raw) {
        if (raw is! Map) {
          throw FormatException(
            'Expected settings object, got ${raw.runtimeType}',
          );
        }
        return AppSettings.fromJson(Map<String, dynamic>.from(raw));
      },
    );
    return response.data;
  }
}
