import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/services/android_firebase_messaging.dart';
import 'device_registration_service.dart';

/// Android uses the default Firebase app generated from google-services.json.
class AndroidPushTokenSource implements PushTokenSource {
  static const _permissionAskedKey = 'nankana.push.android_permission_asked';

  late final _preferences = SharedPreferencesAsync();

  @override
  Future<String?> readToken({
    required bool requestPermission,
    required bool Function() isActive,
  }) async {
    final messaging = await getAndroidFirebaseMessaging();
    var settings = await messaging.getNotificationSettings();
    if (settings.authorizationStatus != AuthorizationStatus.authorized &&
        requestPermission &&
        await _preferences.getBool(_permissionAskedKey) != true &&
        isActive()) {
      // Android 13+ reports denied for both a declined prompt and a prompt
      // that has never been shown. Remember that we asked across launches.
      await _preferences.setBool(_permissionAskedKey, true);
      settings = await messaging.requestPermission();
    }
    if (!isActive() ||
        settings.authorizationStatus != AuthorizationStatus.authorized) {
      return null;
    }
    // Subscribe before register: the platform may report the existing FID
    // before the register() call finishes.
    final registrations = StreamIterator(messaging.onRegistered);
    try {
      final results = await Future.wait<Object?>([
        registrations.moveNext(),
        messaging.register().then((_) => null),
      ], eagerError: true).timeout(const Duration(seconds: 15));
      if (results.first != true || registrations.current.isEmpty) {
        throw StateError('Firebase has not issued an installation ID yet.');
      }
      return registrations.current;
    } finally {
      await registrations.cancel();
    }
  }

  @override
  Stream<String> get tokenChanges => FirebaseMessaging.instance.onRegistered;

  @override
  Future<void> deleteToken() async {
    final messaging = await getAndroidFirebaseMessaging();
    await messaging.unregister();
  }
}
