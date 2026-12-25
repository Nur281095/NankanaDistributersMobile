import 'package:dio/dio.dart';

import '../config/app_config.dart';
import 'api_exception.dart';
import 'api_response.dart';
import 'auth_interceptor.dart';

/// Thin Dio wrapper that understands the Nankana API envelope.
class ApiClient {
  ApiClient({
    required Dio dio,
    required AppConfig config,
  })  : _dio = dio,
        _config = config;

  final Dio _dio;
  final AppConfig _config;

  Dio get dio => _dio;
  AppConfig get config => _config;

  /// Factory used by Riverpod providers.
  static Dio createDio({
    required AppConfig config,
    required AuthInterceptor authInterceptor,
  }) {
    final dio = Dio(
      BaseOptions(
        baseUrl: config.apiBaseUrl,
        connectTimeout: config.connectTimeout,
        receiveTimeout: config.receiveTimeout,
        sendTimeout: config.sendTimeout,
        headers: const {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        responseType: ResponseType.json,
        validateStatus: (status) => status != null && status < 500,
      ),
    );

    dio.interceptors.add(authInterceptor);
    return dio;
  }

  Future<ApiResponse<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    required T Function(Object? data) fromData,
    Options? options,
  }) {
    return _request(
      () => _dio.get<Object?>(
        path,
        queryParameters: queryParameters,
        options: options,
      ),
      fromData: fromData,
    );
  }

  Future<ApiResponse<T>> post<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    required T Function(Object? data) fromData,
    Options? options,
  }) {
    return _request(
      () => _dio.post<Object?>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      ),
      fromData: fromData,
    );
  }

  Future<ApiResponse<T>> put<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    required T Function(Object? data) fromData,
    Options? options,
  }) {
    return _request(
      () => _dio.put<Object?>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      ),
      fromData: fromData,
    );
  }

  Future<ApiResponse<T>> patch<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    required T Function(Object? data) fromData,
    Options? options,
  }) {
    return _request(
      () => _dio.patch<Object?>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      ),
      fromData: fromData,
    );
  }

  Future<ApiResponse<T>> delete<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    required T Function(Object? data) fromData,
    Options? options,
  }) {
    return _request(
      () => _dio.delete<Object?>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      ),
      fromData: fromData,
    );
  }

  /// Raw GET outside the API base (e.g. `/up` health check).
  Future<Response<dynamic>> getAbsolute(
    String url, {
    Options? options,
  }) async {
    try {
      return await _dio.getUri<dynamic>(
        Uri.parse(url),
        options: options ??
            Options(
              responseType: ResponseType.plain,
              // Health endpoint may return HTML; treat 2xx as success.
              validateStatus: (status) => status != null && status < 500,
            ),
      );
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  Future<ApiResponse<T>> _request<T>(
    Future<Response<Object?>> Function() send, {
    required T Function(Object? data) fromData,
  }) async {
    try {
      final response = await send();
      final status = response.statusCode ?? 0;

      if (status == 401) {
        throw const UnauthorizedException();
      }
      if (status == 403) {
        throw ForbiddenException(
          _messageFromBody(response.data),
          _codeFromBody(response.data),
        );
      }
      if (status == 404) {
        throw NotFoundException(
          _messageFromBody(response.data),
          _codeFromBody(response.data),
        );
      }
      if (status == 422) {
        throw mapDioException(
          DioException(
            requestOptions: response.requestOptions,
            response: response,
            type: DioExceptionType.badResponse,
          ),
        );
      }
      if (status < 200 || status >= 300) {
        throw mapDioException(
          DioException(
            requestOptions: response.requestOptions,
            response: response,
            type: DioExceptionType.badResponse,
          ),
        );
      }

      final body = response.data;
      if (body is! Map) {
        throw FormatException(
          'Expected JSON object envelope, got ${body.runtimeType}',
        );
      }

      final json = Map<String, dynamic>.from(body);
      final success = json['success'] as bool? ?? false;
      if (!success) {
        throw ServerException(
          (json['message'] as String?)?.trim().isNotEmpty == true
              ? (json['message'] as String).trim()
              : 'Request failed.',
          statusCode: status,
          code: _codeFromBody(json),
        );
      }

      return ApiResponse.parse(json, fromData: fromData);
    } on ApiException {
      rethrow;
    } on DioException catch (error) {
      throw mapDioException(error);
    } on FormatException catch (error) {
      throw ServerException(error.message);
    }
  }

  static String? _codeFromBody(Object? data) {
    return data is Map && data['code'] is String
        ? data['code'] as String
        : null;
  }

  static String _messageFromBody(Object? data) {
    if (data is Map && data['message'] is String) {
      final message = (data['message'] as String).trim();
      if (message.isNotEmpty) return message;
    }
    return 'Something went wrong. Please try again.';
  }
}
