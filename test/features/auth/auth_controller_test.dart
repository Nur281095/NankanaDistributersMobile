import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';
import 'package:nankana_distributers_mobile/core/auth/session_controller.dart';
import 'package:nankana_distributers_mobile/core/auth/token_storage.dart';
import 'package:nankana_distributers_mobile/core/config/app_config.dart';
import 'package:nankana_distributers_mobile/core/network/api_client.dart';
import 'package:nankana_distributers_mobile/core/network/api_endpoints.dart';
import 'package:nankana_distributers_mobile/core/network/auth_interceptor.dart';
import 'package:nankana_distributers_mobile/core/network/network_providers.dart';
import 'package:nankana_distributers_mobile/features/account/data/device_providers.dart';
import 'package:nankana_distributers_mobile/features/account/data/device_token_store.dart';
import 'package:nankana_distributers_mobile/features/auth/data/auth_controller.dart';

void main() {
  late MemoryTokenStorage storage;
  late MemoryDeviceTokenStore deviceStore;
  late Dio dio;
  late DioAdapter adapter;
  late ProviderContainer container;

  const config = AppConfig(
    apiBaseUrl: 'https://nankanadistributors.com/api/v1',
    appUrl: 'https://nankanadistributors.com',
  );

  setUp(() {
    storage = MemoryTokenStorage();
    deviceStore = MemoryDeviceTokenStore();
    dio = ApiClient.createDio(
      config: config,
      authInterceptor: AuthInterceptor(
        tokenStorage: storage,
        onUnauthorized: () async {},
      ),
    );
    adapter = DioAdapter(dio: dio);
    container = ProviderContainer(
      overrides: [
        tokenStorageProvider.overrideWithValue(storage),
        deviceTokenStoreProvider.overrideWithValue(deviceStore),
        appConfigProvider.overrideWithValue(config),
        dioProvider.overrideWithValue(dio),
        apiClientProvider.overrideWithValue(
          ApiClient(dio: dio, config: config),
        ),
      ],
    );
  });

  tearDown(() => container.dispose());

  test('login stores token and user in session', () async {
    adapter.onPost(
      ApiEndpoints.authLogin,
      (server) => server.reply(200, {
        'success': true,
        'message': 'Login successful.',
        'data': {
          'token': 'tok-1',
          'token_type': 'Bearer',
          'user': {
            'id': 9,
            'name': 'Ali',
            'phone': '03001234567',
            'email': null,
            'status': 'active',
            'email_verified_at': null,
            'created_at': '2026-01-01T00:00:00+00:00',
          },
        },
      }),
      data: Matchers.any,
    );
    adapter.onPost(
      ApiEndpoints.devicesToken,
      (server) => server.reply(201, {
        'success': true,
        'message': 'Device token saved.',
        'data': {
          'id': 1,
          'platform': 'android',
          'status': 'active',
          'created_at': '2026-01-01T00:00:00+00:00',
          'updated_at': '2026-01-01T00:00:00+00:00',
        },
      }),
      data: Matchers.any,
    );

    final user = await container.read(authControllerProvider).login(
          phone: '03001234567',
          password: 'password1',
        );

    expect(user.id, 9);
    expect(await storage.readToken(), 'tok-1');
    expect(
      container.read(sessionControllerProvider).isAuthenticated,
      isTrue,
    );
  });

  test('logout clears session even when API fails', () async {
    await storage.writeToken('tok-1');
    await container
        .read(sessionControllerProvider.notifier)
        .setAuthenticated('tok-1');

    adapter.onPost(
      ApiEndpoints.authLogout,
      (server) => server.reply(500, {
        'success': false,
        'message': 'Server error',
      }),
      data: Matchers.any,
    );

    await container.read(authControllerProvider).logout();

    expect(await storage.hasToken(), isFalse);
    expect(
      container.read(sessionControllerProvider).status,
      SessionStatus.guest,
    );
  });
}
