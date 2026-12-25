/// Environment and URL configuration for the mobile app.
///
/// Production and local Herd both use the official hostname
/// (`docs/DOMAINS.md`). Override via `--dart-define` when needed:
///
/// ```bash
/// flutter run \
///   --dart-define=API_BASE_URL=https://nankanadistributors.com/api/v1 \
///   --dart-define=APP_URL=https://nankanadistributors.com
/// ```
class AppConfig {
  const AppConfig({
    required this.apiBaseUrl,
    required this.appUrl,
    this.connectTimeout = const Duration(seconds: 20),
    this.receiveTimeout = const Duration(seconds: 30),
    this.sendTimeout = const Duration(seconds: 30),
  });

  /// REST API base, including `/api/v1` (no trailing slash).
  final String apiBaseUrl;

  /// Public site origin used for `/up` and `/storage/...` image URLs.
  final String appUrl;

  final Duration connectTimeout;
  final Duration receiveTimeout;
  final Duration sendTimeout;

  /// Health check lives outside `/api/v1`.
  String get healthUrl => '$appUrl/up';

  /// Public legal pages required for the Google Play listing and available
  /// directly from the app registration flow.
  String get privacyPolicyUrl => '$appUrl/privacy-policy';
  String get termsOfServiceUrl => '$appUrl/terms-of-service';
  String get accountDeletionUrl => '$appUrl/account-deletion';

  /// Absolute URL for a relative storage path from the API.
  ///
  /// API returns paths like `catalog/products/xyz.jpg`.
  /// Full URL = `{APP_URL}/storage/{path}`.
  String storageUrl(String? relativePath) {
    if (relativePath == null || relativePath.isEmpty) {
      return '';
    }
    if (relativePath.startsWith('http://') ||
        relativePath.startsWith('https://')) {
      return relativePath;
    }
    final cleaned = relativePath.startsWith('/')
        ? relativePath.substring(1)
        : relativePath;
    if (cleaned.startsWith('storage/')) {
      return '$appUrl/$cleaned';
    }
    return '$appUrl/storage/$cleaned';
  }

  static const AppConfig production = AppConfig(
    apiBaseUrl: 'https://nankanadistributors.com/api/v1',
    appUrl: 'https://nankanadistributors.com',
  );

  /// Resolves config from compile-time dart-defines, falling back to production.
  factory AppConfig.fromEnvironment() {
    const apiBaseUrl = String.fromEnvironment(
      'API_BASE_URL',
      defaultValue: 'https://nankanadistributors.com/api/v1',
    );
    const appUrl = String.fromEnvironment(
      'APP_URL',
      defaultValue: 'https://nankanadistributors.com',
    );
    return AppConfig(
      apiBaseUrl: _stripTrailingSlash(apiBaseUrl),
      appUrl: _stripTrailingSlash(appUrl),
    );
  }

  static String _stripTrailingSlash(String value) {
    if (value.length > 1 && value.endsWith('/')) {
      return value.substring(0, value.length - 1);
    }
    return value;
  }
}
