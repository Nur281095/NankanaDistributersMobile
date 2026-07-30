import 'package:flutter/material.dart';

import '../core/widgets/component_library_preview_screen.dart';
import '../features/auth/forgot_password_screen.dart';
import '../features/auth/login_screen.dart';
import '../features/auth/register_screen.dart';
import '../features/auth/reset_password_screen.dart';
import '../features/auth/session_expired_screen.dart';
import '../features/bootstrap/offline_bootstrap_screen.dart';
import '../features/bootstrap/splash_screen.dart';
import '../features/bootstrap/welcome_screen.dart';
import '../features/catalog/brand_products_screen.dart';
import '../features/catalog/company_brands_screen.dart';
import '../features/catalog/offer_placeholder_screen.dart';
import '../features/catalog/product_detail_screen.dart';
import '../features/home/home_shell.dart';
import '../features/search/search_screen.dart';
import 'app_routes.dart';

Route<dynamic>? onGenerateAppRoute(RouteSettings settings) {
  switch (settings.name) {
    case AppRoutes.splash:
      return MaterialPageRoute(builder: (_) => const SplashScreen(), settings: settings);
    case AppRoutes.offline:
      return MaterialPageRoute(
        builder: (_) => const OfflineBootstrapScreen(),
        settings: settings,
      );
    case AppRoutes.welcome:
      return MaterialPageRoute(builder: (_) => const WelcomeScreen(), settings: settings);
    case AppRoutes.login:
      return MaterialPageRoute(builder: (_) => const LoginScreen(), settings: settings);
    case AppRoutes.register:
      return MaterialPageRoute(builder: (_) => const RegisterScreen(), settings: settings);
    case AppRoutes.forgotPassword:
      return MaterialPageRoute(
        builder: (_) => const ForgotPasswordScreen(),
        settings: settings,
      );
    case AppRoutes.resetPassword:
      final phone = settings.arguments is String ? settings.arguments as String : '';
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
      final isGuest = settings.arguments == true;
      return MaterialPageRoute(
        builder: (_) => HomeShell(isGuest: isGuest),
        settings: settings,
      );
    case AppRoutes.componentLibrary:
      return MaterialPageRoute(
        builder: (_) => const ComponentLibraryPreviewScreen(),
        settings: settings,
      );
    case AppRoutes.companyBrands:
      final companyId =
          settings.arguments is String ? settings.arguments as String : '';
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
        builder: (_) => BrandProductsScreen(
          brandId: brandId,
          companyId: companyId,
        ),
        settings: settings,
      );
    case AppRoutes.productDetail:
      final productId =
          settings.arguments is String ? settings.arguments as String : '';
      return MaterialPageRoute(
        builder: (_) => ProductDetailScreen(productId: productId),
        settings: settings,
      );
    case AppRoutes.search:
      final q = settings.arguments is String ? settings.arguments as String : null;
      return MaterialPageRoute(
        builder: (_) => SearchScreen(initialQuery: q),
        settings: settings,
      );
    case AppRoutes.offerPlaceholder:
      final title =
          settings.arguments is String ? settings.arguments as String : null;
      return MaterialPageRoute(
        builder: (_) => OfferPlaceholderScreen(
          title: title ?? 'Ramadan Wholesale Mega Deal',
        ),
        settings: settings,
      );
    default:
      return MaterialPageRoute(builder: (_) => const SplashScreen(), settings: settings);
  }
}
