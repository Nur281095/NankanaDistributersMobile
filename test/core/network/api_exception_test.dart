import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nankana_distributers_mobile/core/network/api_exception.dart';

void main() {
  group('mapDioException', () {
    test('maps connection errors to NetworkException', () {
      final error = DioException(
        requestOptions: RequestOptions(path: '/settings'),
        type: DioExceptionType.connectionError,
      );

      expect(mapDioException(error), isA<NetworkException>());
    });

    test('maps 401 to UnauthorizedException', () {
      final error = DioException(
        requestOptions: RequestOptions(path: '/auth/profile'),
        type: DioExceptionType.badResponse,
        response: Response(
          requestOptions: RequestOptions(path: '/auth/profile'),
          statusCode: 401,
          data: {'success': false, 'message': 'Unauthenticated.'},
        ),
      );

      final mapped = mapDioException(error);
      expect(mapped, isA<UnauthorizedException>());
      expect(mapped.message, 'Unauthenticated.');
    });

    test('maps 422 with field errors to ValidationException', () {
      final error = DioException(
        requestOptions: RequestOptions(path: '/auth/login'),
        type: DioExceptionType.badResponse,
        response: Response(
          requestOptions: RequestOptions(path: '/auth/login'),
          statusCode: 422,
          data: {
            'success': false,
            'message': 'The given data was invalid.',
            'errors': {
              'phone': ['The phone format is invalid.'],
              'password': ['The password field is required.'],
            },
          },
        ),
      );

      final mapped = mapDioException(error);
      expect(mapped, isA<ValidationException>());
      final validation = mapped as ValidationException;
      expect(validation.errors['phone']!.first, contains('phone format'));
      expect(validation.displayMessage, contains('phone format'));
    });

    test('maps 403 to ForbiddenException', () {
      final error = DioException(
        requestOptions: RequestOptions(path: '/auth/login'),
        type: DioExceptionType.badResponse,
        response: Response(
          requestOptions: RequestOptions(path: '/auth/login'),
          statusCode: 403,
          data: {'success': false, 'message': 'Account blocked.'},
        ),
      );

      final mapped = mapDioException(error);
      expect(mapped, isA<ForbiddenException>());
      expect(mapped.message, 'Account blocked.');
    });

    test('passes through existing ApiException', () {
      const original = UnauthorizedException();
      expect(mapDioException(original), same(original));
    });
  });
}
