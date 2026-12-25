import 'package:flutter_test/flutter_test.dart';
import 'package:nankana_distributers_mobile/core/network/api_exception.dart';
import 'package:nankana_distributers_mobile/core/network/error_presenter.dart';

void main() {
  group('presentApiError', () {
    test('uses ApiException displayMessage', () {
      expect(
        presentApiError(const NetworkException()),
        contains('internet'),
      );
    });

    test('falls back for unknown errors', () {
      expect(presentApiError(StateError('boom')), contains('went wrong'));
    });
  });

  group('shouldForceReauth', () {
    test('true only for UnauthorizedException', () {
      expect(shouldForceReauth(const UnauthorizedException()), isTrue);
      expect(shouldForceReauth(const ForbiddenException()), isFalse);
    });
  });
}
