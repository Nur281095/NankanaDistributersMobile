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
  static const offerDetail = '/offers/detail';

  // Phase 5 — Checkout & Payment
  static const cart = '/cart';
  static const checkout = '/checkout';
  static const orderSuccess = '/checkout/success';
  static const paymentInitiating = '/checkout/payment/initiating';
  static const paymentWebView = '/checkout/payment/webview';
  static const paymentSuccess = '/checkout/payment/success';
  static const paymentFailed = '/checkout/payment/failed';
  static const paymentPending = '/checkout/payment/pending';

  // Phase 6 — Orders & Notifications
  static const orderDetail = '/orders/detail';
  static const notifications = '/notifications';
  static const notificationPreferences = '/notifications/preferences';

  // Phase 7 — Account, Address & Support
  static const editProfile = '/account/edit-profile';
  static const changePassword = '/account/change-password';
  static const addresses = '/account/addresses';
  static const addressForm = '/account/addresses/form';
  static const support = '/account/support';
  static const deliveryLocation = '/account/delivery-location';
  static const shopVerification = '/account/shop-verification';
  static const phoneVerification = '/account/phone-verification';
  static const rewards = '/account/rewards';
  static const pushNotificationFlow = '/dev/push-notification-flow';
}
