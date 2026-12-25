import 'package:flutter_test/flutter_test.dart';
import 'package:nankana_distributers_mobile/core/auth/token_storage.dart';

void main() {
  group('MemoryTokenStorage', () {
    test('read/write/clear round-trip', () async {
      final storage = MemoryTokenStorage();

      expect(await storage.hasToken(), isFalse);
      expect(await storage.readToken(), isNull);

      await storage.writeToken('sanctum-token-abc');
      expect(await storage.hasToken(), isTrue);
      expect(await storage.readToken(), 'sanctum-token-abc');

      await storage.clearToken();
      expect(await storage.hasToken(), isFalse);
      expect(await storage.readToken(), isNull);
    });
  });
}
