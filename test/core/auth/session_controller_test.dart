import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nankana_distributers_mobile/core/auth/session_controller.dart';
import 'package:nankana_distributers_mobile/core/auth/token_storage.dart';

void main() {
  group('SessionController', () {
    late ProviderContainer container;
    late MemoryTokenStorage storage;

    setUp(() {
      storage = MemoryTokenStorage();
      container = ProviderContainer(
        overrides: [
          tokenStorageProvider.overrideWithValue(storage),
        ],
      );
    });

    tearDown(() {
      container.dispose();
    });

    test('restore sets guest when no token', () async {
      final session = container.read(sessionControllerProvider.notifier);
      await session.restore();

      expect(
        container.read(sessionControllerProvider).status,
        SessionStatus.guest,
      );
    });

    test('setAuthenticated persists token', () async {
      final session = container.read(sessionControllerProvider.notifier);
      await session.setAuthenticated('token-123');

      final state = container.read(sessionControllerProvider);
      expect(state.status, SessionStatus.authenticated);
      expect(state.token, 'token-123');
      expect(await storage.readToken(), 'token-123');
    });

    test('markExpired clears token and sets expired', () async {
      final session = container.read(sessionControllerProvider.notifier);
      await session.setAuthenticated('token-123');
      await session.markExpired();

      final state = container.read(sessionControllerProvider);
      expect(state.status, SessionStatus.expired);
      expect(state.token, isNull);
      expect(await storage.hasToken(), isFalse);
    });

    test('clear without expired returns to guest', () async {
      final session = container.read(sessionControllerProvider.notifier);
      await session.setAuthenticated('token-123');
      await session.clear(expired: false);

      expect(
        container.read(sessionControllerProvider).status,
        SessionStatus.guest,
      );
    });
  });
}
