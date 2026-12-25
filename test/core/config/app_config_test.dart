import 'package:flutter_test/flutter_test.dart';
import 'package:nankana_distributers_mobile/core/config/app_config.dart';

void main() {
  group('AppConfig', () {
    const config = AppConfig(
      apiBaseUrl: 'https://nankanadistributors.com/api/v1',
      appUrl: 'https://nankanadistributors.com',
    );

    test('healthUrl points at /up on app origin', () {
      expect(config.healthUrl, 'https://nankanadistributors.com/up');
    });

    test('storageUrl prefixes relative paths', () {
      expect(
        config.storageUrl('catalog/products/xyz.jpg'),
        'https://nankanadistributors.com/storage/catalog/products/xyz.jpg',
      );
    });

    test('storageUrl keeps absolute URLs', () {
      expect(
        config.storageUrl('https://cdn.example.com/a.jpg'),
        'https://cdn.example.com/a.jpg',
      );
    });

    test('storageUrl handles empty and storage-prefixed paths', () {
      expect(config.storageUrl(null), isEmpty);
      expect(config.storageUrl(''), isEmpty);
      expect(
        config.storageUrl('storage/logo.png'),
        'https://nankanadistributors.com/storage/logo.png',
      );
      expect(
        config.storageUrl('/catalog/a.png'),
        'https://nankanadistributors.com/storage/catalog/a.png',
      );
    });

    test('production defaults match official domains', () {
      expect(
        AppConfig.production.apiBaseUrl,
        'https://nankanadistributors.com/api/v1',
      );
      expect(
        AppConfig.production.appUrl,
        'https://nankanadistributors.com',
      );
    });
  });
}
