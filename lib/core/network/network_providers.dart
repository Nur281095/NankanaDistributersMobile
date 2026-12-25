import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/session_controller.dart';
import '../config/app_config.dart';
import '../connectivity/connectivity_service.dart';
import '../services/health_api.dart';
import '../services/settings_api.dart';
import 'api_client.dart';
import 'auth_interceptor.dart';

final appConfigProvider = Provider<AppConfig>((ref) {
  return AppConfig.fromEnvironment();
});

final connectivityServiceProvider = Provider<ConnectivityService>((ref) {
  return ConnectivityService();
});

final authInterceptorProvider = Provider<AuthInterceptor>((ref) {
  final storage = ref.watch(tokenStorageProvider);
  final session = ref.watch(sessionControllerProvider.notifier);
  return createAuthInterceptor(
    tokenStorage: storage,
    sessionController: session,
  );
});

final dioProvider = Provider<Dio>((ref) {
  final config = ref.watch(appConfigProvider);
  final authInterceptor = ref.watch(authInterceptorProvider);
  return ApiClient.createDio(
    config: config,
    authInterceptor: authInterceptor,
  );
});

final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient(
    dio: ref.watch(dioProvider),
    config: ref.watch(appConfigProvider),
  );
});

final settingsApiProvider = Provider<SettingsApi>((ref) {
  return SettingsApi(ref.watch(apiClientProvider));
});

final healthApiProvider = Provider<HealthApi>((ref) {
  return HealthApi(
    client: ref.watch(apiClientProvider),
    config: ref.watch(appConfigProvider),
  );
});
