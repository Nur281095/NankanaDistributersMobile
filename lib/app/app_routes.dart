/// Routes used by bootstrap, auth, and the main shell.
abstract final class AppRoutes {
  static const splash = '/';
  static const offline = '/offline';
  static const welcome = '/welcome';
  static const login = '/login';
  static const register = '/register';
  static const forgotPassword = '/forgot-password';
  static const resetPassword = '/reset-password';
  static const sessionExpired = '/session-expired';
  /// Main shell (Home tab). Pass `true` as arguments for guest mode.
  static const home = '/home';
  /// @Deprecated — alias kept so older call sites keep compiling during Phase 2.
  static const homePlaceholder = home;
  static const componentLibrary = '/dev/component-library';

  // Phase 3 — Catalog & Search
  static const companyBrands = '/catalog/company';
  static const brandProducts = '/catalog/brand';
  static const productDetail = '/catalog/product';
  static const search = '/search';
  static const offerPlaceholder = '/offers/placeholder';
}
