import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';
import 'package:nankana_distributers_mobile/core/auth/token_storage.dart';
import 'package:nankana_distributers_mobile/core/config/app_config.dart';
import 'package:nankana_distributers_mobile/core/network/api_client.dart';
import 'package:nankana_distributers_mobile/core/network/api_endpoints.dart';
import 'package:nankana_distributers_mobile/core/network/api_exception.dart';
import 'package:nankana_distributers_mobile/core/network/auth_interceptor.dart';

void main() {
  late Dio dio;
  late DioAdapter adapter;
  late ApiClient client;
  late MemoryTokenStorage storage;
  var unauthorizedCalls = 0;

  const config = AppConfig(
    apiBaseUrl: 'https://nankanadistributors.com/api/v1',
    appUrl: 'https://nankanadistributors.com',
  );

  setUp(() {
    unauthorizedCalls = 0;
    storage = MemoryTokenStorage();
    dio = ApiClient.createDio(
      config: config,
      authInterceptor: AuthInterceptor(
        tokenStorage: storage,
        onUnauthorized: () async {
          unauthorizedCalls += 1;
        },
      ),
    );
    adapter = DioAdapter(dio: dio);
    client = ApiClient(dio: dio, config: config);
  });

  test('attaches Bearer token from storage', () async {
    await storage.writeToken('abc-token');

    adapter.onGet(
      ApiEndpoints.authProfile,
      (server) => server.reply(200, {
        'success': true,
        'message': null,
        'data': {'id': 1, 'name': 'Ali'},
      }),
      headers: {
        Headers.contentTypeHeader: Matchers.any,
        'Accept': 'application/json',
        'Authorization': 'Bearer abc-token',
      },
    );

    final response = await client.get<Map<String, dynamic>>(
      ApiEndpoints.authProfile,
      fromData: (raw) => Map<String, dynamic>.from(raw! as Map),
    );

    expect(response.data['name'], 'Ali');
  });

  test('401 triggers onUnauthorized and throws UnauthorizedException',
      () async {
    await storage.writeToken('stale-token');

    adapter.onGet(
      ApiEndpoints.authProfile,
      (server) => server.reply(401, {
        'success': false,
        'message': 'Unauthenticated.',
      }),
    );

    await expectLater(
      () => client.get<Object?>(
        ApiEndpoints.authProfile,
        fromData: (raw) => raw,
      ),
      throwsA(isA<UnauthorizedException>()),
    );

    expect(unauthorizedCalls, 1);
  });

  test('422 throws ValidationException with field errors', () async {
    adapter.onPost(
      ApiEndpoints.authLogin,
      (server) => server.reply(422, {
        'success': false,
        'message': 'The given data was invalid.',
        'errors': {
          'phone': ['The phone format is invalid.'],
        },
      }),
      data: Matchers.any,
    );

    await expectLater(
      () => client.post<Object?>(
        ApiEndpoints.authLogin,
        data: {'phone': 'bad', 'password': 'x'},
        fromData: (raw) => raw,
      ),
      throwsA(
        isA<ValidationException>().having(
          (e) => e.firstError,
          'firstError',
          contains('phone format'),
        ),
      ),
    );
  });
}
