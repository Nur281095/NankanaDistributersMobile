import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';
import 'package:nankana_distributers_mobile/core/auth/token_storage.dart';
import 'package:nankana_distributers_mobile/core/config/app_config.dart';
import 'package:nankana_distributers_mobile/core/network/api_client.dart';
import 'package:nankana_distributers_mobile/core/network/api_endpoints.dart';
import 'package:nankana_distributers_mobile/core/network/auth_interceptor.dart';
import 'package:nankana_distributers_mobile/features/account/data/device_api.dart';
import 'package:nankana_distributers_mobile/features/account/data/device_registration_service.dart';
import 'package:nankana_distributers_mobile/features/account/data/device_token_store.dart';

void main() {
  late Dio dio;
  late DioAdapter adapter;
  late DeviceApi api;
  late List<RequestOptions> requests;

  const config = AppConfig(
    apiBaseUrl: 'https://nankanadistributors.com/api/v1',
    appUrl: 'https://nankanadistributors.com',
  );

  setUp(() {
    final storage = MemoryTokenStorage();
    // ignore: discarded_futures
    storage.writeToken('tok');
    dio = ApiClient.createDio(
      config: config,
      authInterceptor: AuthInterceptor(
        tokenStorage: storage,
        onUnauthorized: () async {},
      ),
    );
    requests = [];
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          requests.add(options);
          handler.next(options);
        },
      ),
    );
    adapter = DioAdapter(dio: dio);
    api = DeviceApi(ApiClient(dio: dio, config: config));
  });

  test('register posts token + platform and maps record', () async {
    adapter.onPost(
      ApiEndpoints.devicesToken,
      (server) => server.reply(201, {
        'success': true,
        'message': 'Device token saved.',
        'data': {
          'id': 3,
          'platform': 'ios',
          'status': 'active',
          'created_at': '2026-08-06T10:00:00+00:00',
          'updated_at': '2026-08-06T10:00:00+00:00',
        },
      }),
      data: {'token': 'fcm-abc', 'platform': 'ios'},
    );

    final record = await api.register(token: 'fcm-abc', platform: 'ios');
    expect(record.id, 3);
    expect(record.platform, 'ios');
    expect(record.status, 'active');
  });

  test('unregister deletes token body', () async {
    adapter.onDelete(
      ApiEndpoints.devicesToken,
      (server) => server.reply(200, {
        'success': true,
        'message': 'Device token removed.',
        'data': null,
      }),
      data: {'token': 'fcm-abc'},
    );

    await api.unregister(token: 'fcm-abc');
  });

  test('DeviceRegistrationService sync stores and registers token', () async {
    final store = MemoryDeviceTokenStore();
    final source = FakePushTokenSource('fcm-abc');
    addTearDown(source.close);

    adapter.onPost(ApiEndpoints.devicesToken, (server) {
      return server.reply(201, {
        'success': true,
        'data': {'id': 1, 'platform': 'android', 'status': 'active'},
      });
    }, data: {'token': 'fcm-abc', 'platform': 'android'});

    final service = DeviceRegistrationService(
      api: api,
      store: store,
      source: source,
    );
    addTearDown(service.dispose);
    await service.syncAfterLogin();

    expect(requests.single.method, 'POST');
    expect(await store.readToken(), 'fcm-abc');
  });

  test(
    'DeviceRegistrationService unregisterOnLogout deletes stored token',
    () async {
      final store = MemoryDeviceTokenStore();
      await store.writeToken('fcm-xyz');
      final source = FakePushTokenSource('fcm-xyz');
      addTearDown(source.close);

      adapter.onDelete(ApiEndpoints.devicesToken, (server) {
        return server.reply(200, {'success': true, 'data': null});
      }, data: {'token': 'fcm-xyz'});

      final service = DeviceRegistrationService(
        api: api,
        store: store,
        source: source,
      );
      await service.unregisterOnLogout();

      expect(requests.single.method, 'DELETE');
      expect(source.deleted, isTrue);
      expect(await store.readToken(), isNull);
    },
  );

  test(
    'registers a rotated FCM token and removes the old device record',
    () async {
      final store = MemoryDeviceTokenStore();
      final source = FakePushTokenSource('first-token');
      addTearDown(source.close);
      final service = DeviceRegistrationService(
        api: api,
        store: store,
        source: source,
      );
      addTearDown(service.dispose);
      for (final token in ['first-token', 'rotated-token']) {
        adapter.onPost(
          ApiEndpoints.devicesToken,
          (server) => server.reply(201, {
            'success': true,
            'data': {'id': 1, 'platform': 'android', 'status': 'active'},
          }),
          data: {'token': token, 'platform': 'android'},
        );
      }
      adapter.onDelete(ApiEndpoints.devicesToken, (server) {
        return server.reply(200, {'success': true, 'data': null});
      }, data: {'token': 'first-token'});

      await service.syncAfterLogin();
      source.rotate('rotated-token');
      await service.refresh();

      expect(await store.readToken(), 'rotated-token');
      expect(requests.map((request) => request.method), [
        'POST',
        'POST',
        'DELETE',
      ]);
    },
  );

  test(
    'does not register after logout while waiting for an FCM token',
    () async {
      final store = MemoryDeviceTokenStore();
      final source = FakePushTokenSource(null);
      final pending = source.pending = Completer<String?>();
      addTearDown(source.close);
      final service = DeviceRegistrationService(
        api: api,
        store: store,
        source: source,
      );
      addTearDown(service.dispose);
      adapter.onPost(ApiEndpoints.devicesToken, (server) {
        return server.reply(201, {
          'success': true,
          'data': {'id': 1},
        });
      }, data: Matchers.any);

      final sync = service.syncAfterLogin();
      await source.started.future;
      await service.unregisterOnLogout();
      pending.complete('late-token');
      await sync;

      expect(requests, isEmpty);
      expect(await store.readToken(), isNull);
    },
  );

  test(
    'denied notification permission does not create a placeholder token',
    () async {
      final store = MemoryDeviceTokenStore();
      final source = FakePushTokenSource(null);
      addTearDown(source.close);
      final service = DeviceRegistrationService(
        api: api,
        store: store,
        source: source,
      );
      addTearDown(service.dispose);

      await service.syncAfterLogin();

      expect(requests, isEmpty);
      expect(await store.readToken(), isNull);
    },
  );
}

class FakePushTokenSource implements PushTokenSource {
  FakePushTokenSource(this.token);

  final _changes = StreamController<String>.broadcast(sync: true);
  final started = Completer<void>();
  String? token;
  Completer<String?>? pending;
  bool deleted = false;

  void rotate(String next) {
    token = next;
    _changes.add(next);
  }

  @override
  Future<String?> readToken({
    required bool requestPermission,
    required bool Function() isActive,
  }) async {
    if (!started.isCompleted) started.complete();
    return pending == null ? token : pending!.future;
  }

  @override
  Stream<String> get tokenChanges => _changes.stream;

  @override
  Future<void> deleteToken() async => deleted = true;

  Future<void> close() => _changes.close();
}
