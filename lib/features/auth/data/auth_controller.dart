import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/session_controller.dart';
import '../../../core/models/user.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/network/network_providers.dart';
import '../../account/data/device_providers.dart';
import '../../cart/data/cart_providers.dart';
import 'auth_api.dart';

final authApiProvider = Provider<AuthApi>((ref) {
  return AuthApi(ref.watch(apiClientProvider));
});

/// Auth use-cases used by login/register/logout/reset screens.
class AuthController {
  AuthController(this._ref);

  final Ref _ref;

  AuthApi get _api => _ref.read(authApiProvider);
  SessionController get _session =>
      _ref.read(sessionControllerProvider.notifier);

  Future<User> login({required String phone, required String password}) async {
    final result = await _api.login(phone: phone, password: password);
    await _session.setAuthenticated(result.token, user: result.user);
    unawaited(_ref.read(deviceRegistrationProvider).syncAfterLogin());
    return result.user;
  }

  Future<User> register({
    required String name,
    required String phone,
    required String password,
    required String passwordConfirmation,
    String? email,
    String? area,
    String? shopName,
    String? accountType,
  }) async {
    final result = await _api.register(
      name: name,
      phone: phone,
      password: password,
      passwordConfirmation: passwordConfirmation,
      email: email,
      area: area,
      shopName: shopName,
      accountType: accountType,
    );
    await _session.setAuthenticated(result.token, user: result.user);
    unawaited(_ref.read(deviceRegistrationProvider).syncAfterLogin());
    return result.user;
  }

  Future<void> logout() async {
    await _ref.read(deviceRegistrationProvider).unregisterOnLogout();
    try {
      await _api.logout();
    } on ApiException {
      // Prefer local sign-out even if the revoke call fails.
    } finally {
      await _session.clear(expired: false);
    }
  }

  /// Deletes the remote account, then removes all local authenticated state.
  ///
  /// Unlike logout, failure keeps the user signed in so they can retry and do
  /// not mistakenly believe that their account has been removed.
  Future<void> deleteAccount() async {
    await _api.deleteAccount();
    await _ref.read(deviceRegistrationProvider).clearStoredToken();
    await _session.clear(expired: false);
  }

  Future<String?> forgotPassword({required String phone}) {
    return _api.forgotPassword(phone: phone);
  }

  Future<String?> resetPassword({
    required String phone,
    required String token,
    required String password,
    required String passwordConfirmation,
  }) {
    return _api.resetPassword(
      phone: phone,
      token: token,
      password: password,
      passwordConfirmation: passwordConfirmation,
    );
  }

  /// Login and logout are handled by the providers watching the session. A
  /// change of account type or verification while signed in also changes prices.
  void _applyUser(User user) {
    final previous = _ref.read(sessionControllerProvider).user;
    _session.setUser(user);
    if (previous == null ||
        (previous.accountType == user.accountType &&
            previous.shopVerificationStatus == user.shopVerificationStatus)) {
      return;
    }
    if (_ref.exists(cartControllerProvider)) {
      unawaited(_ref.read(cartControllerProvider).reloadPrices());
    }
  }

  /// Fetches profile and updates the session user cache.
  Future<User> refreshProfile() async {
    final user = await _api.profile();
    _applyUser(user);
    return user;
  }

  Future<User> updateProfile({
    String? name,
    String? phone,
    String? email,
    String? area,
    String? shopName,
    String? password,
    String? passwordConfirmation,
    ({Uint8List bytes, String filename})? photo,
  }) async {
    final user = await _api.updateProfile(
      name: name,
      phone: phone,
      email: email,
      area: area,
      shopName: shopName,
      password: password,
      passwordConfirmation: passwordConfirmation,
      photo: photo,
    );
    _applyUser(user);
    // A new number changes server-side flags such as `phone_verified`.
    try {
      return await refreshProfile();
    } on ApiException {
      return user; // The update itself succeeded.
    }
  }
}

final authControllerProvider = Provider<AuthController>((ref) {
  return AuthController(ref);
});
