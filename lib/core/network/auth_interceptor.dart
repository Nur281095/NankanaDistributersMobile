import 'package:dio/dio.dart';

import '../auth/session_controller.dart';
import '../auth/token_storage.dart';
import 'api_exception.dart';

/// Attaches `Authorization: Bearer {token}` and maps 401 → session expired.
///
/// Handles both [onError] (when Dio rejects the status) and [onResponse]
/// (when [BaseOptions.validateStatus] accepts 4xx, as our client does).
class AuthInterceptor extends Interceptor {
  AuthInterceptor({
    required TokenStorage tokenStorage,
    required Future<void> Function() onUnauthorized,
  })  : _tokenStorage = tokenStorage,
        _onUnauthorized = onUnauthorized;

  final TokenStorage _tokenStorage;
  final Future<void> Function() _onUnauthorized;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await _tokenStorage.readToken();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) async {
    if (response.statusCode == 401) {
      await _onUnauthorized();
    }
    handler.next(response);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.response?.statusCode == 401) {
      await _onUnauthorized();
      handler.reject(
        DioException(
          requestOptions: err.requestOptions,
          response: err.response,
          type: err.type,
          error: const UnauthorizedException(),
        ),
      );
      return;
    }
    handler.next(err);
  }
}

/// Builds an [AuthInterceptor] wired to [SessionController].
AuthInterceptor createAuthInterceptor({
  required TokenStorage tokenStorage,
  required SessionController sessionController,
}) {
  return AuthInterceptor(
    tokenStorage: tokenStorage,
    onUnauthorized: sessionController.markExpired,
  );
}
