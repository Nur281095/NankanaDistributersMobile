import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

Future<FirebaseMessaging>? _messaging;

/// Shares Firebase initialization between Android registration and tap handling.
Future<FirebaseMessaging> getAndroidFirebaseMessaging() =>
    _messaging ??= _initialize();

Future<FirebaseMessaging> _initialize() async {
  try {
    if (Firebase.apps.isEmpty) await Firebase.initializeApp();
    return FirebaseMessaging.instance;
  } catch (_) {
    _messaging = null;
    rethrow;
  }
}
