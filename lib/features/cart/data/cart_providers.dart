import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/session_controller.dart';
import '../../../core/models/app_settings.dart';
import '../../../core/network/network_providers.dart';
import '../../../core/settings/app_settings_controller.dart';
import '../cart_controller.dart';
import 'cart_api.dart';
import 'cart_mock_data.dart';

final cartApiProvider = Provider<CartApi>((ref) {
  return CartApi(
    client: ref.watch(apiClientProvider),
    config: ref.watch(appConfigProvider),
  );
});

final cartControllerProvider = Provider<CartController>((ref) {
  final controller = CartController(
    api: ref.watch(cartApiProvider),
    isAuthenticated: () => ref.read(sessionControllerProvider).isAuthenticated,
    freeDeliveryMinAmount: () =>
        ref.read(appSettingsProvider)?.freeDeliveryMinAmount ??
        CartMockData.freeDeliveryMinAmount,
    deliveryCharges: () =>
        ref.read(appSettingsProvider)?.deliveryCharges ??
        CartMockData.deliveryCharges,
    taxPercent: () =>
        ref.read(appSettingsProvider)?.taxPercent ?? CartMockData.taxPercent,
  );

  var disposed = false;
  ref.onDispose(() {
    disposed = true;
    controller.dispose();
  });

  ref.listen<SessionState>(sessionControllerProvider, (previous, next) {
    final wasAuth = previous?.isAuthenticated ?? false;
    if (next.isAuthenticated && !wasAuth) {
      unawaited(controller.onAuthenticated());
    } else if (!next.isAuthenticated && wasAuth) {
      // Avoid notifying CartScope while a descendant is building.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (disposed) return;
        controller.resetLocal();
      });
    }
  });

  // Rebuild free-delivery / fee labels when public settings arrive or change.
  // Must be post-frame: checkout watches settings during build, and notifying
  // CartController synchronously marks CartScope dirty mid-build.
  ref.listen<AppSettings?>(appSettingsProvider, (previous, next) {
    if (previous?.freeDeliveryMinAmount == next?.freeDeliveryMinAmount &&
        previous?.deliveryCharges == next?.deliveryCharges &&
        previous?.taxPercent == next?.taxPercent) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (disposed) return;
      controller.refreshPricingFromSettings();
    });
  });

  if (ref.read(sessionControllerProvider).isAuthenticated) {
    unawaited(controller.refresh());
  }

  return controller;
});
