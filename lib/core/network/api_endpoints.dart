/// Path constants relative to [AppConfig.apiBaseUrl].
///
/// Phase 0 only calls [health] (via app URL) and [settings].
/// Remaining paths are declared here so later phases stay consistent.
abstract final class ApiEndpoints {
  // ── Infrastructure ──────────────────────────────────────────────
  /// Not under `/api/v1` — resolve via [AppConfig.healthUrl].
  static const String health = '/up';
  static const String settings = '/settings';

  // ── Auth ────────────────────────────────────────────────────────
  static const String authRegister = '/auth/register';
  static const String authLogin = '/auth/login';
  static const String authLogout = '/auth/logout';
  static const String authAccount = '/auth/account';
  static const String authForgotPassword = '/auth/forgot-password';
  static const String authResetPassword = '/auth/reset-password';
  static const String authProfile = '/auth/profile';
  static String authProfilePhoto(String photo) =>
      '$authProfile/photo/${Uri.encodeComponent(photo)}';

  // ── Phone verification ──────────────────────────────────────────
  static const String phoneVerification = '/auth/phone-verification';
  static const String phoneVerificationFirebase = '$phoneVerification/firebase';

  // ── Shop verification ───────────────────────────────────────────
  static const String shopVerification = '/shop-verification';

  // ── Loyalty ─────────────────────────────────────────────────────
  static const String loyalty = '/loyalty';
  static const String loyaltyHistory = '/loyalty/history';
  static const String loyaltyRewards = '/loyalty/rewards';

  // ── Home ────────────────────────────────────────────────────────
  static const String home = '/home';
  static String homeSectionOrder(int id) => '$home/sections/$id/order';

  // ── Catalog ─────────────────────────────────────────────────────
  static const String companies = '/companies';
  static String company(int id) => '/companies/$id';
  static String companyBrands(int id) => '/companies/$id/brands';
  static String brand(int id) => '/brands/$id';
  static String brandProducts(int id) => '/brands/$id/products';
  static const String productsSearch = '/products/search';
  static const String productsSuggested = '/products/suggested';
  static String product(int id) => '/products/$id';
  static String offer(int id) => '/offers/$id';
  static String offerProducts(int id) => '/offers/$id/products';

  // ── Cart ────────────────────────────────────────────────────────
  static const String cart = '/cart';
  static const String cartItems = '/cart/items';
  static String cartItem(int id) => '/cart/items/$id';

  // ── Addresses ───────────────────────────────────────────────────
  static const String addresses = '/addresses';
  static String address(int id) => '/addresses/$id';
  static String addressLocation(int id) => '${address(id)}/location';
  static String addressCoverageRequests(int id) =>
      '${address(id)}/coverage-requests';

  // ── Checkout ────────────────────────────────────────────────────
  static const String checkoutSummary = '/checkout/summary';
  static const String checkoutPlaceOrder = '/checkout/place-order';

  // ── Payments ────────────────────────────────────────────────────
  static const String paymentsInitiate = '/payments/initiate';

  // ── Orders ──────────────────────────────────────────────────────
  static const String orders = '/orders';
  static String order(int id) => '/orders/$id';
  static String orderCancel(int id) => '/orders/$id/cancel';

  // ── Notifications ───────────────────────────────────────────────
  static const String notifications = '/notifications';
  static const String notificationPreferences = '/notifications/preferences';
  static const String notificationsUnreadCount = '/notifications/unread-count';
  static const String notificationsReadAll = '/notifications/read-all';
  static String notificationRead(int id) => '/notifications/$id/read';

  // ── Devices ─────────────────────────────────────────────────────
  static const String devicesToken = '/devices/token';
}
