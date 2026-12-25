import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';
import 'package:nankana_distributers_mobile/core/auth/session_controller.dart';
import 'package:nankana_distributers_mobile/core/auth/token_storage.dart';
import 'package:nankana_distributers_mobile/core/config/app_config.dart';
import 'package:nankana_distributers_mobile/core/connectivity/connectivity_service.dart';
import 'package:nankana_distributers_mobile/core/network/api_client.dart';
import 'package:nankana_distributers_mobile/core/network/api_endpoints.dart';
import 'package:nankana_distributers_mobile/core/network/auth_interceptor.dart';
import 'package:nankana_distributers_mobile/core/network/network_providers.dart';
import 'package:nankana_distributers_mobile/features/account/data/device_providers.dart';
import 'package:nankana_distributers_mobile/features/account/data/device_token_store.dart';
import 'package:nankana_distributers_mobile/features/bootstrap/bootstrap_service.dart';

class _FakeConnectivity extends ConnectivityService {
  _FakeConnectivity(this._online);

  final bool _online;

  @override
  Future<bool> hasNetworkInterface() async => _online;
}

void main() {
  late MemoryTokenStorage storage;
  late Dio dio;
  late DioAdapter adapter;
  late ProviderContainer container;

  const config = AppConfig(
    apiBaseUrl: 'https://nankanadistributors.com/api/v1',
    appUrl: 'https://nankanadistributors.com',
  );

  Map<String, dynamic> settingsPayload() => {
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
      };

  ProviderContainer build({required bool online}) {
    storage = MemoryTokenStorage();
    dio = Dio(
      BaseOptions(
        baseUrl: config.apiBaseUrl,
        headers: const {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        validateStatus: (status) => status != null && status < 500,
      ),
    );
    adapter = DioAdapter(dio: dio);

    late final ProviderContainer c;
    c = ProviderContainer(
      overrides: [
        tokenStorageProvider.overrideWithValue(storage),
        deviceTokenStoreProvider.overrideWithValue(MemoryDeviceTokenStore()),
        appConfigProvider.overrideWithValue(config),
        connectivityServiceProvider.overrideWithValue(
          _FakeConnectivity(online),
        ),
        dioProvider.overrideWithValue(dio),
        apiClientProvider.overrideWith(
          (ref) => ApiClient(dio: dio, config: config),
        ),
      ],
    );

    dio.interceptors.add(
      AuthInterceptor(
        tokenStorage: storage,
        onUnauthorized: () =>
            c.read(sessionControllerProvider.notifier).markExpired(),
      ),
    );

    return c;
  }

  tearDown(() {
    container.dispose();
  });

  test('offline interface → offline destination', () async {
    container = build(online: false);
    final result = await container.read(bootstrapServiceProvider).run();
    expect(result.destination, BootstrapDestination.offline);
  });

  test('healthy + no token → welcome', () async {
    container = build(online: true);
    adapter.onGet(config.healthUrl, (s) => s.reply(200, 'OK'));
    adapter.onGet(ApiEndpoints.settings, (s) => s.reply(200, settingsPayload()));

    final result = await container.read(bootstrapServiceProvider).run();
    expect(result.destination, BootstrapDestination.welcome);
    expect(
      container.read(sessionControllerProvider).status,
      SessionStatus.guest,
    );
  });

  test('healthy + valid token → home', () async {
    container = build(online: true);
    await storage.writeToken('valid-token');
    adapter.onGet(config.healthUrl, (s) => s.reply(200, 'OK'));
    adapter.onGet(ApiEndpoints.settings, (s) => s.reply(200, settingsPayload()));
    adapter.onGet(
      ApiEndpoints.authProfile,
      (s) => s.reply(200, {
        'success': true,
        'message': null,
        'data': {
          'id': 1,
          'name': 'Ali',
          'phone': '03001234567',
          'email': null,
          'status': 'active',
          'email_verified_at': null,
          'created_at': '2026-01-01T00:00:00+00:00',
        },
      }),
    );
    adapter.onPost(
      ApiEndpoints.devicesToken,
      (s) => s.reply(201, {
        'success': true,
        'data': {
          'id': 1,
          'platform': 'android',
          'status': 'active',
        },
      }),
      data: Matchers.any,
    );

    final result = await container.read(bootstrapServiceProvider).run();
    expect(result.destination, BootstrapDestination.home);
    expect(
      container.read(sessionControllerProvider).user?.phone,
      '03001234567',
    );
  });

  test('stale token → welcome (not session-expired)', () async {
    container = build(online: true);
    await storage.writeToken('stale');
    adapter.onGet(config.healthUrl, (s) => s.reply(200, 'OK'));
    adapter.onGet(ApiEndpoints.settings, (s) => s.reply(200, settingsPayload()));
    adapter.onGet(
      ApiEndpoints.authProfile,
      (s) => s.reply(401, {
        'success': false,
        'message': 'Unauthenticated.',
      }),
    );

    final result = await container.read(bootstrapServiceProvider).run();
    expect(result.destination, BootstrapDestination.welcome);
    expect(
      container.read(sessionControllerProvider).status,
      SessionStatus.guest,
    );
  });
}
