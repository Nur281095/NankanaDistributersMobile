import 'package:dio/dio.dart';

/// Typed failure from the Nankana API or network layer.
sealed class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode, this.code});

  final String message;
  final int? statusCode;

  /// Machine-readable server `code`, e.g. `shop_verification_required`.
  final String? code;

  /// User-facing copy suitable for [AppToast] / [ErrorBanner].
  String get displayMessage => message;

  @override
  String toString() => 'ApiException($statusCode): $message';
}

/// Request never reached the server (offline, DNS, timeout).
final class NetworkException extends ApiException {
  const NetworkException([
    super.message = 'No internet connection. Please try again.',
  ]) : super(statusCode: null);
}

/// HTTP 401 — clear session and route to session-expired.
final class UnauthorizedException extends ApiException {
  const UnauthorizedException([
    super.message = 'Your session has expired. Please sign in again.',
  ]) : super(statusCode: 401);
}

/// HTTP 403 — blocked/inactive account or forbidden action.
final class ForbiddenException extends ApiException {
  const ForbiddenException([
    super.message = 'You do not have permission to perform this action.',
    String? code,
  ]) : super(statusCode: 403, code: code);
}

/// HTTP 404.
final class NotFoundException extends ApiException {
  const NotFoundException([
    super.message = 'Resource not found.',
    String? code,
  ]) : super(statusCode: 404, code: code);
}

/// HTTP 422 — field validation errors from Laravel.
final class ValidationException extends ApiException {
  const ValidationException(
    super.message, {
    this.errors = const {},
    super.code,
  }) : super(statusCode: 422);

  /// Field → list of messages, e.g. `{ "phone": ["The phone format is invalid."] }`.
  final Map<String, List<String>> errors;

  /// First validation message across all fields, if any.
  String? get firstError {
    for (final messages in errors.values) {
      if (messages.isNotEmpty) return messages.first;
    }
    return null;
  }

  @override
  String get displayMessage => firstError ?? message;
}

/// Any other non-success HTTP / API envelope failure.
final class ServerException extends ApiException {
  const ServerException(
    super.message, {
    super.statusCode,
    super.code,
  });
}

/// Maps a [DioException] (or raw error) into a typed [ApiException].
ApiException mapDioException(Object error) {
  if (error is ApiException) return error;

  if (error is! DioException) {
    return ServerException(error.toString());
  }

  switch (error.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
    case DioExceptionType.transformTimeout:
    case DioExceptionType.connectionError:
      return const NetworkException();
    case DioExceptionType.cancel:
      return const NetworkException('Request was cancelled.');
    case DioExceptionType.badCertificate:
      return const NetworkException('Secure connection failed.');
    case DioExceptionType.badResponse:
      return _fromResponse(error.response);
    case DioExceptionType.unknown:
      if (error.error is ApiException) {
        return error.error! as ApiException;
      }
      return const NetworkException();
  }
}

ApiException _fromResponse(Response<dynamic>? response) {
  final status = response?.statusCode;
  final body = response?.data;
  final parsed = _parseErrorBody(body);

  switch (status) {
    case 401:
      return UnauthorizedException(parsed.message);
    case 403:
      return ForbiddenException(parsed.message, parsed.code);
    case 404:
      return NotFoundException(parsed.message, parsed.code);
    case 422:
      return ValidationException(
        parsed.message,
        errors: parsed.errors,
        code: parsed.code,
      );
    default:
      return ServerException(
        parsed.message,
        statusCode: status,
        code: parsed.code,
      );
  }
}

({String message, String? code, Map<String, List<String>> errors})
    _parseErrorBody(
  Object? body,
) {
  if (body is! Map) {
    return (
      message: 'Something went wrong. Please try again.',
      code: null,
      errors: const <String, List<String>>{},
    );
  }

  final map = Map<String, dynamic>.from(body);
  final message = (map['message'] as String?)?.trim();
  final rawErrors = map['errors'];
  final errors = <String, List<String>>{};

  if (rawErrors is Map) {
    rawErrors.forEach((key, value) {
      if (value is List) {
        errors[key.toString()] = value.map((e) => e.toString()).toList();
      } else if (value != null) {
        errors[key.toString()] = [value.toString()];
      }
    });
  }

  return (
    message: (message != null && message.isNotEmpty)
        ? message
        : 'Something went wrong. Please try again.',
    code: map['code'] is String ? map['code'] as String : null,
    errors: errors,
  );
}
