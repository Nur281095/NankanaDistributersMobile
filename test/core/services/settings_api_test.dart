import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';
import 'package:nankana_distributers_mobile/core/config/app_config.dart';
import 'package:nankana_distributers_mobile/core/network/api_client.dart';
import 'package:nankana_distributers_mobile/core/network/api_endpoints.dart';
import 'package:nankana_distributers_mobile/core/network/api_exception.dart';
import 'package:nankana_distributers_mobile/core/network/auth_interceptor.dart';
import 'package:nankana_distributers_mobile/core/auth/token_storage.dart';
import 'package:nankana_distributers_mobile/core/services/settings_api.dart';

void main() {
  late Dio dio;
  late DioAdapter adapter;
  late SettingsApi settingsApi;
  late MemoryTokenStorage storage;

  setUp(() {
    storage = MemoryTokenStorage();
    const config = AppConfig(
      apiBaseUrl: 'https://nankanadistributors.com/api/v1',
      appUrl: 'https://nankanadistributors.com',
    );
    dio = ApiClient.createDio(
      config: config,
      authInterceptor: AuthInterceptor(
        tokenStorage: storage,
        onUnauthorized: () async {},
      ),
    );
    adapter = DioAdapter(dio: dio);
    settingsApi = SettingsApi(ApiClient(dio: dio, config: config));
  });

  test('fetch parses public settings success payload', () async {
    adapter.onGet(
      ApiEndpoints.settings,
      (server) => server.reply(200, {
        'success': true,
        'message': null,
        'data': {
          'business_name': 'Al Basit Traders',
          'currency': 'PKR',
          'free_delivery_min_amount': 999,
          'delivery_charges': 150,
          'min_order_amount': 0,
          'order_cancel_limit_minutes': 5,
          'cod_enabled': true,
          'jazzcash_enabled': false,
          'easypaisa_enabled': false,
          'support_phone': '03001234567',
          'support_whatsapp': '923001234567',
          'support_email': 'support@nankanadistributors.com',
        },
      }),
    );

    final settings = await settingsApi.fetch();

    expect(settings.businessName, 'Al Basit Traders');
    expect(settings.currency, 'PKR');
    expect(settings.codEnabled, isTrue);
    expect(settings.deliveryCharges, 150);
  });

  test('fetch throws ValidationException-like ServerException on failure',
      () async {
    adapter.onGet(
      ApiEndpoints.settings,
      (server) => server.reply(500, {
        'success': false,
        'message': 'Server error',
      }),
    );

    // 500 is rejected by validateStatus (< 500), so DioException → mapped.
    expect(
      () => settingsApi.fetch(),
      throwsA(isA<ApiException>()),
    );
  });

  test('fetch throws when envelope success is false', () async {
    adapter.onGet(
      ApiEndpoints.settings,
      (server) => server.reply(200, {
        'success': false,
        'message': 'Unavailable',
        'data': null,
      }),
    );

    expect(
      () => settingsApi.fetch(),
      throwsA(
        isA<ServerException>().having(
          (e) => e.message,
          'message',
          'Unavailable',
        ),
      ),
    );
  });
}
