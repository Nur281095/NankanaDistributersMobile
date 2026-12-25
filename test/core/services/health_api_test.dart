import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';
import 'package:nankana_distributers_mobile/core/auth/token_storage.dart';
import 'package:nankana_distributers_mobile/core/config/app_config.dart';
import 'package:nankana_distributers_mobile/core/network/api_client.dart';
import 'package:nankana_distributers_mobile/core/network/auth_interceptor.dart';
import 'package:nankana_distributers_mobile/core/services/health_api.dart';

void main() {
  late Dio dio;
  late DioAdapter adapter;
  late HealthApi healthApi;

  const config = AppConfig(
    apiBaseUrl: 'https://nankanadistributors.com/api/v1',
    appUrl: 'https://nankanadistributors.com',
  );

  setUp(() {
    dio = ApiClient.createDio(
      config: config,
      authInterceptor: AuthInterceptor(
        tokenStorage: MemoryTokenStorage(),
        onUnauthorized: () async {},
      ),
    );
    adapter = DioAdapter(dio: dio);
    healthApi = HealthApi(
      client: ApiClient(dio: dio, config: config),
      config: config,
    );
  });

  test('check returns healthy on 200', () async {
    adapter.onGet(
      config.healthUrl,
      (server) => server.reply(200, 'OK'),
    );

    final result = await healthApi.check();
    expect(result.isHealthy, isTrue);
    expect(result.statusCode, 200);
  });

  test('check returns unhealthy on connection failure', () async {
    adapter.onGet(
      config.healthUrl,
      (server) => server.throws(
        0,
        DioException(
          requestOptions: RequestOptions(path: config.healthUrl),
          type: DioExceptionType.connectionError,
        ),
      ),
    );

    final result = await healthApi.check();
    expect(result.isHealthy, isFalse);
  });
}
