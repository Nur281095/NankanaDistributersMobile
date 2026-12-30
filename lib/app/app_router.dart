import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/auth/session_controller.dart';
import '../core/settings/app_settings_controller.dart';
import '../core/widgets/component_library_preview_screen.dart';
import '../features/auth/forgot_password_screen.dart';
import '../features/auth/login_screen.dart';
import '../features/auth/register_screen.dart';
import '../features/auth/reset_password_screen.dart';
import '../features/auth/session_expired_screen.dart';
import '../features/bootstrap/offline_bootstrap_screen.dart';
import '../features/bootstrap/splash_screen.dart';
import '../features/bootstrap/welcome_screen.dart';
import '../features/cart/cart_screen.dart';
import '../features/catalog/brand_products_screen.dart';
import '../features/catalog/company_brands_screen.dart';
import '../features/catalog/offer_detail_screen.dart';
import '../features/catalog/offer_placeholder_screen.dart';
import '../features/catalog/product_detail_screen.dart';
import '../features/account/address_book_screen.dart';
import '../features/account/address_form_screen.dart';
import '../features/account/change_password_screen.dart';
import '../features/account/delivery_location_screen.dart';
import '../features/account/edit_profile_screen.dart';
import '../features/account/push_notification_flow_screen.dart';
import '../features/account/support_screen.dart';
import '../features/checkout/checkout_flow_screen.dart';
import '../features/checkout/screens/order_success_screen.dart';
import '../features/checkout/screens/payment_failed_screen.dart';
import '../features/checkout/screens/payment_initiating_screen.dart';
import '../features/checkout/screens/payment_pending_screen.dart';
import '../features/checkout/screens/payment_success_screen.dart';
import '../features/checkout/screens/payment_webview_screen.dart';
import '../features/home/home_shell.dart';
import '../features/loyalty/rewards_screen.dart';
import '../features/notifications/notifications_screen.dart';
import '../features/notifications/notification_preferences_screen.dart';
import '../features/orders/order_detail_screen.dart';
import '../features/phone_verification/phone_verification_controller.dart';
import '../features/phone_verification/phone_verification_screen.dart';
import '../features/search/search_screen.dart';
import '../features/shop_verification/shop_verification_screen.dart';
import 'app_routes.dart';

/// Routes the phone and shop verification gates never replace.
const _openRoutes = {
  AppRoutes.splash,
  AppRoutes.offline,
  AppRoutes.welcome,
  AppRoutes.login,
  AppRoutes.register,
  AppRoutes.forgotPassword,
  AppRoutes.resetPassword,
  AppRoutes.sessionExpired,
  AppRoutes.phoneVerification,
};

Route<dynamic>? onGenerateAppRoute(RouteSettings settings) {
  final route = _buildRoute(settings);
  if (_openRoutes.contains(settings.name)) return route;
  // Keep the result type, or `pushNamed<bool>` would fail.
  return route is MaterialPageRoute<bool>
      ? _gated<bool>(route)
      : _gated<dynamic>(route);
}

MaterialPageRoute<T> _gated<T>(MaterialPageRoute<T> route) {
  return MaterialPageRoute<T>(
    builder: (_) => _VerificationGate(builder: route.builder),
    settings: route.settings,
  );
}

/// Shows only phone verification, then only shop verification, while the
/// signed-in account needs it.
class _VerificationGate extends ConsumerStatefulWidget {
  const _VerificationGate({required this.builder});

  final WidgetBuilder builder;

  @override
  ConsumerState<_VerificationGate> createState() => _VerificationGateState();
}

class _VerificationGateState extends ConsumerState<_VerificationGate> {
  bool _phoneBlocked = false;
  bool _shopBlocked = false;

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(sessionControllerProvider).user;
    final settings = ref.watch(appSettingsProvider);
    final phoneRequired =
        ref.watch(phoneVerificationUsesFirebaseProvider) &&
        settings?.phoneVerificationRequired == true;
    final route = ModalRoute.of(context);
    final wasShopBlocked = _shopBlocked;
    // Stays blocked while logging out, until the route is removed.
    if (user != null) {
      _phoneBlocked = phoneRequired && !user.phoneVerified;
      // A temporary password is changed first, and an unverified number may
      // still be corrected.
      final allowed =
          (user.mustChangePassword &&
              route?.settings.name == AppRoutes.changePassword) ||
          (settings?.phoneVerificationRequired == true &&
              !user.phoneVerified &&
              route?.settings.name == AppRoutes.editProfile);
      _shopBlocked =
          !allowed &&
          settings?.shopVerificationRequired == true &&
          !user.isCustomer &&
          user.shopVerificationStatus != 'verified';
    }
    if (_phoneBlocked) return const PhoneVerificationScreen();
    if (_shopBlocked) {
      return const ShopVerificationScreen(key: ValueKey('gate'), gate: true);
    }
    // A status push opened on top of the gate is not needed once approved.
    if (wasShopBlocked &&
        route != null &&
        !route.isFirst &&
        route.settings.name == AppRoutes.shopVerification) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (route.isActive) route.navigator?.removeRoute(route);
      });
    }
    return widget.builder(context);
  }
}

MaterialPageRoute<dynamic> _buildRoute(RouteSettings settings) {
  switch (settings.name) {
    case AppRoutes.splash:
      return MaterialPageRoute(
        builder: (_) => const SplashScreen(),
        settings: settings,
      );
    case AppRoutes.offline:
      return MaterialPageRoute(
        builder: (_) => const OfflineBootstrapScreen(),
        settings: settings,
      );
    case AppRoutes.welcome:
      return MaterialPageRoute(
        builder: (_) => const WelcomeScreen(),
        settings: settings,
      );
    case AppRoutes.login:
      return MaterialPageRoute(
        builder: (_) => const LoginScreen(),
        settings: settings,
      );
    case AppRoutes.register:
      return MaterialPageRoute(
        builder: (_) => const RegisterScreen(),
        settings: settings,
      );
    case AppRoutes.forgotPassword:
      return MaterialPageRoute(
        builder: (_) => const ForgotPasswordScreen(),
        settings: settings,
      );
    case AppRoutes.resetPassword:
      final phone = settings.arguments is String
          ? settings.arguments as String
          : '';
      return MaterialPageRoute(
        builder: (_) => ResetPasswordScreen(phone: phone),
        settings: settings,
      );
    case AppRoutes.sessionExpired:
      return MaterialPageRoute(
        builder: (_) => const SessionExpiredScreen(),
        settings: settings,
      );
    case AppRoutes.home:
      final args = settings.arguments;
      final isGuest = args == true || (args is Map && args['isGuest'] == true);
      final initialTab = args is Map
          ? (args['initialTab'] as num?)?.toInt() ?? 0
          : 0;
      return MaterialPageRoute(
        builder: (_) =>
            HomeShell(isGuest: isGuest, initialTabIndex: initialTab),
        settings: settings,
      );
    case AppRoutes.componentLibrary:
      return MaterialPageRoute(
        builder: (_) => const ComponentLibraryPreviewScreen(),
        settings: settings,
      );
    case AppRoutes.companyBrands:
      final companyId = settings.arguments is String
          ? settings.arguments as String
          : '';
      return MaterialPageRoute(
        builder: (_) => CompanyBrandsScreen(companyId: companyId),
        settings: settings,
      );
    case AppRoutes.brandProducts:
      final args = settings.arguments;
      String brandId = '';
      String companyId = '';
      if (args is Map) {
        brandId = args['brandId'] as String? ?? '';
        companyId = args['companyId'] as String? ?? '';
      }
      return MaterialPageRoute(
        builder: (_) =>
            BrandProductsScreen(brandId: brandId, companyId: companyId),
        settings: settings,
      );
    case AppRoutes.productDetail:
      final productId = settings.arguments is String
          ? settings.arguments as String
          : '';
      return MaterialPageRoute(
        builder: (_) => ProductDetailScreen(productId: productId),
        settings: settings,
      );
    case AppRoutes.search:
      final q = settings.arguments is String
          ? settings.arguments as String
          : null;
      return MaterialPageRoute(
        builder: (_) => SearchScreen(initialQuery: q),
        settings: settings,
      );
    case AppRoutes.offerPlaceholder:
      final title = settings.arguments is String
          ? settings.arguments as String
          : null;
      return MaterialPageRoute(
        builder: (_) => OfferPlaceholderScreen(
          title: title ?? 'Ramadan Wholesale Mega Deal',
        ),
        settings: settings,
      );
    case AppRoutes.offerDetail:
      final args = settings.arguments;
      final id = int.tryParse('${args is Map ? args['offerId'] : args}') ?? 0;
      return MaterialPageRoute(
        builder: (_) => OfferDetailScreen(offerId: id),
        settings: settings,
      );
    case AppRoutes.cart:
      return MaterialPageRoute(
        builder: (_) => const CartPage(),
        settings: settings,
      );
    case AppRoutes.checkout:
      return MaterialPageRoute(
        builder: (_) => CheckoutFlowScreen.fromArgs(settings.arguments),
        settings: settings,
      );
    case AppRoutes.orderSuccess:
      return MaterialPageRoute(
        builder: (_) => OrderSuccessScreen.fromArgs(settings.arguments),
        settings: settings,
      );
    case AppRoutes.paymentInitiating:
      return MaterialPageRoute(
        builder: (_) => PaymentInitiatingScreen.fromArgs(settings.arguments),
        settings: settings,
      );
    case AppRoutes.paymentWebView:
      return MaterialPageRoute(
        builder: (_) => PaymentWebViewScreen.fromArgs(settings.arguments),
        settings: settings,
      );
    case AppRoutes.paymentSuccess:
      return MaterialPageRoute(
        builder: (_) => PaymentSuccessScreen.fromArgs(settings.arguments),
        settings: settings,
      );
    case AppRoutes.paymentFailed:
      return MaterialPageRoute(
        builder: (_) => PaymentFailedScreen.fromArgs(settings.arguments),
        settings: settings,
      );
    case AppRoutes.paymentPending:
      return MaterialPageRoute(
        builder: (_) => PaymentPendingScreen.fromArgs(settings.arguments),
        settings: settings,
      );
    case AppRoutes.orderDetail:
      return MaterialPageRoute(
        builder: (_) => OrderDetailScreen.fromArgs(settings.arguments),
        settings: settings,
      );
    case AppRoutes.notifications:
      return MaterialPageRoute(
        builder: (_) => NotificationsScreen.fromArgs(settings.arguments),
        settings: settings,
      );
    case AppRoutes.notificationPreferences:
      return MaterialPageRoute(
        builder: (_) => const NotificationPreferencesScreen(),
        settings: settings,
      );
    case AppRoutes.editProfile:
      return MaterialPageRoute(
        builder: (_) => EditProfileScreen.fromArgs(settings.arguments),
        settings: settings,
      );
    case AppRoutes.changePassword:
      return MaterialPageRoute(
        builder: (_) => ChangePasswordScreen.fromArgs(settings.arguments),
        settings: settings,
      );
    case AppRoutes.addresses:
      return MaterialPageRoute(
        builder: (_) => AddressBookScreen.fromArgs(settings.arguments),
        settings: settings,
      );
    case AppRoutes.addressForm:
      return MaterialPageRoute(
        builder: (_) => AddressFormScreen.fromArgs(settings.arguments),
        settings: settings,
      );
    case AppRoutes.deliveryLocation:
      return MaterialPageRoute<bool>(
        builder: (_) => DeliveryLocationScreen.fromArgs(settings.arguments),
        settings: settings,
      );
    case AppRoutes.support:
      return MaterialPageRoute(
        builder: (_) => SupportScreen.fromArgs(settings.arguments),
        settings: settings,
      );
    case AppRoutes.shopVerification:
      return MaterialPageRoute(
        builder: (_) => const ShopVerificationScreen(),
        settings: settings,
      );
    case AppRoutes.phoneVerification:
      return MaterialPageRoute(
        builder: (_) => const PhoneVerificationScreen(),
        settings: settings,
      );
    case AppRoutes.rewards:
      return MaterialPageRoute(
        builder: (_) => const RewardsScreen(),
        settings: settings,
      );
    case AppRoutes.pushNotificationFlow:
      return MaterialPageRoute(
        builder: (_) => const PushNotificationFlowScreen(),
        settings: settings,
      );
    default:
      return MaterialPageRoute(
        builder: (_) => const SplashScreen(),
        settings: settings,
      );
  }
}
