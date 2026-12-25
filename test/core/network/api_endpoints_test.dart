import 'package:flutter_test/flutter_test.dart';
import 'package:nankana_distributers_mobile/core/network/api_endpoints.dart';

void main() {
  group('ApiEndpoints', () {
    test('covers all planned mobile API paths', () {
      // Infrastructure
      expect(ApiEndpoints.settings, '/settings');
      expect(ApiEndpoints.health, '/up');

      // Auth
      expect(ApiEndpoints.authRegister, '/auth/register');
      expect(ApiEndpoints.authLogin, '/auth/login');
      expect(ApiEndpoints.authLogout, '/auth/logout');
      expect(ApiEndpoints.authForgotPassword, '/auth/forgot-password');
      expect(ApiEndpoints.authResetPassword, '/auth/reset-password');
      expect(ApiEndpoints.authProfile, '/auth/profile');

      // Home + catalog
      expect(ApiEndpoints.home, '/home');
      expect(ApiEndpoints.companies, '/companies');
      expect(ApiEndpoints.company(7), '/companies/7');
      expect(ApiEndpoints.companyBrands(7), '/companies/7/brands');
      expect(ApiEndpoints.brand(3), '/brands/3');
      expect(ApiEndpoints.brandProducts(3), '/brands/3/products');
      expect(ApiEndpoints.productsSearch, '/products/search');
      expect(ApiEndpoints.productsSuggested, '/products/suggested');
      expect(ApiEndpoints.product(99), '/products/99');

      // Cart / addresses / checkout
      expect(ApiEndpoints.cart, '/cart');
      expect(ApiEndpoints.cartItems, '/cart/items');
      expect(ApiEndpoints.cartItem(4), '/cart/items/4');
      expect(ApiEndpoints.addresses, '/addresses');
      expect(ApiEndpoints.address(2), '/addresses/2');
      expect(ApiEndpoints.checkoutSummary, '/checkout/summary');
      expect(ApiEndpoints.checkoutPlaceOrder, '/checkout/place-order');

      // Payments / orders / notifications / devices
      expect(ApiEndpoints.paymentsInitiate, '/payments/initiate');
      expect(ApiEndpoints.orders, '/orders');
      expect(ApiEndpoints.order(11), '/orders/11');
      expect(ApiEndpoints.orderCancel(11), '/orders/11/cancel');
      expect(ApiEndpoints.notifications, '/notifications');
      expect(ApiEndpoints.notificationsUnreadCount, '/notifications/unread-count');
      expect(ApiEndpoints.notificationsReadAll, '/notifications/read-all');
      expect(ApiEndpoints.notificationRead(5), '/notifications/5/read');
      expect(ApiEndpoints.devicesToken, '/devices/token');
    });
  });
}
