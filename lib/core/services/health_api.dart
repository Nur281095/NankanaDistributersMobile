import '../config/app_config.dart';
import '../network/api_client.dart';
import '../network/api_exception.dart';

/// Result of `GET {APP_URL}/up`.
class HealthCheckResult {
  const HealthCheckResult({
    required this.isHealthy,
    this.statusCode,
  });

  final bool isHealthy;
  final int? statusCode;
}

/// Laravel health endpoint (outside `/api/v1`).
class HealthApi {
  HealthApi({
    required ApiClient client,
    required AppConfig config,
  })  : _client = client,
        _config = config;

  final ApiClient _client;
  final AppConfig _config;

  Future<HealthCheckResult> check() async {
    try {
      final response = await _client.getAbsolute(_config.healthUrl);
      final status = response.statusCode ?? 0;
      return HealthCheckResult(
        isHealthy: status >= 200 && status < 300,
        statusCode: status,
      );
    } on NetworkException {
      return const HealthCheckResult(isHealthy: false);
    } on ApiException catch (error) {
      return HealthCheckResult(
        isHealthy: false,
        statusCode: error.statusCode,
      );
    }
  }
}
