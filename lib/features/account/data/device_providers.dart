import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/session_controller.dart';
import '../../../core/network/network_providers.dart';
import 'android_push_token_source.dart';
import 'device_api.dart';
import 'device_registration_service.dart';
import 'device_token_store.dart';

final deviceApiProvider = Provider<DeviceApi>((ref) {
  return DeviceApi(ref.watch(apiClientProvider));
});

final deviceTokenStoreProvider = Provider<DeviceTokenStore>((ref) {
  return SecureDeviceTokenStore();
});

final deviceRegistrationProvider = Provider<DeviceRegistrationService>((ref) {
  final android = !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
  final service = DeviceRegistrationService(
    api: ref.watch(deviceApiProvider),
    store: ref.watch(deviceTokenStoreProvider),
    source: android ? AndroidPushTokenSource() : null,
  );
  if (android) {
    ref.listen(sessionControllerProvider, (previous, next) {
      if (previous?.isAuthenticated == true && !next.isAuthenticated) {
        unawaited(service.clearStoredToken());
      }
    });
  }
  ref.onDispose(service.dispose);
  return service;
});
