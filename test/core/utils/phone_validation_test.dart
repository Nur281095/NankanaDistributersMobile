import 'package:flutter_test/flutter_test.dart';
import 'package:nankana_distributers_mobile/core/utils/phone_validation.dart';

void main() {
  group('isValidPakistanPhone', () {
    test('accepts 03XXXXXXXXX', () {
      expect(isValidPakistanPhone('03001234567'), isTrue);
    });

    test('rejects short or invalid prefixes', () {
      expect(isValidPakistanPhone('0300123456'), isFalse);
      expect(isValidPakistanPhone('04001234567'), isFalse);
      expect(isValidPakistanPhone(''), isFalse);
    });
  });

  group('isValidAppPassword', () {
    test('requires 8+ chars with letters and numbers', () {
      expect(isValidAppPassword('password1'), isTrue);
      expect(isValidAppPassword('short1'), isFalse);
      expect(isValidAppPassword('longpassword'), isFalse);
      expect(isValidAppPassword('12345678'), isFalse);
    });
  });
}
