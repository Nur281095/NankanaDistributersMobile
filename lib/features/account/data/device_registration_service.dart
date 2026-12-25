import 'dart:async';

import '../../../core/network/api_exception.dart';
import 'device_api.dart';
import 'device_token_store.dart';

abstract interface class PushTokenSource {
  Future<String?> readToken({
    required bool requestPermission,
    required bool Function() isActive,
  });
  Stream<String> get tokenChanges;
  Future<void> deleteToken();
}

/// Registers real Android push tokens for the active authenticated session.
class DeviceRegistrationService {
  DeviceRegistrationService({
    required DeviceApi api,
    required DeviceTokenStore store,
    required PushTokenSource? source,
  }) : _api = api,
       _store = store,
       _source = source;

  final DeviceApi _api;
  final DeviceTokenStore _store;
  final PushTokenSource? _source;
  StreamSubscription<String>? _subscription;
  Future<void> _writes = Future.value();
  Future<void>? _sync;
  String? _registeredToken;
  int _generation = 0;
  bool _active = false;

  Future<void> syncAfterLogin() {
    if (_source == null) return Future.value();
    _active = true;
    return refresh(requestPermission: true);
  }

  /// Rechecks Android permission and retries registration on app resume.
  Future<void> refresh({bool requestPermission = false}) async {
    if (!_active) return;
    final pending = _sync;
    if (pending != null) return pending;

    final sync = _sync = _readAndRegister(_generation, requestPermission);
    try {
      await sync;
    } finally {
      if (identical(_sync, sync)) _sync = null;
    }
  }

  Future<void> _readAndRegister(int generation, bool requestPermission) async {
    try {
      await _writes;
      if (!_isCurrent(generation)) return;
      final token = await _source!.readToken(
        requestPermission: requestPermission,
        isActive: () => _isCurrent(generation),
      );
      if (!_isCurrent(generation)) return;

      _subscription ??= _source.tokenChanges.listen(
        (_) => unawaited(refresh()),
        onError: (Object _) {},
      );

      await _enqueue(() async {
        if (!_isCurrent(generation)) return;
        if (token == null) {
          await _revoke(canCallBackend: true);
          return;
        }
        if (token.isEmpty ||
            token.startsWith('install_') ||
            token == _registeredToken) {
          return;
        }

        final previousToken = _registeredToken ?? await _readStoredToken();
        if (!_isCurrent(generation)) return;
        await _api.register(token: token, platform: 'android');
        // Logout waits for queued writes, including a registration already
        // in flight, so it can revoke the correct token.
        _registeredToken = token;
        await _store.writeToken(token);
        if (previousToken != null &&
            previousToken != token &&
            _isCurrent(generation)) {
          await _unregister(previousToken);
        }
      });
    } catch (_) {
      // Retry on resume or token refresh. Push setup cannot block login.
    }
  }

  Future<void> unregisterOnLogout() => _endSession(canCallBackend: true);

  /// The server has already removed the account or the session has expired.
  Future<void> clearStoredToken() => _endSession(canCallBackend: false);

  Future<void> _endSession({required bool canCallBackend}) {
    if (_source == null) return _store.clearToken().onError((_, _) {});
    _stopListening();
    return _enqueue(() => _revoke(canCallBackend: canCallBackend));
  }

  void dispose() => _stopListening();

  void _stopListening() {
    _active = false;
    _generation++;
    _sync = null;
    unawaited(_subscription?.cancel());
    _subscription = null;
  }

  Future<void> _revoke({required bool canCallBackend}) async {
    final token = _registeredToken ?? await _readStoredToken();
    if (token == null) return;

    // Even if our API is unreachable, an FCM deletion invalidates the token.
    final backend = canCallBackend ? _unregister(token) : Future.value(false);
    var invalidated = token.startsWith('install_');
    if (!invalidated) {
      try {
        await _source!.deleteToken().timeout(const Duration(seconds: 5));
        invalidated = true;
      } catch (_) {
        // Retain the token if neither revocation succeeds so it can be retried.
      }
    }
    final unregistered = await backend;
    if (invalidated || unregistered) {
      _registeredToken = null;
      await _store.clearToken();
    }
  }

  Future<String?> _readStoredToken() async {
    try {
      return await _store.readToken();
    } catch (_) {
      return null;
    }
  }

  Future<bool> _unregister(String token) async {
    try {
      await _api.unregister(token: token);
      return true;
    } on NotFoundException {
      return true;
    } catch (_) {
      return false;
    }
  }

  bool _isCurrent(int generation) => _active && generation == _generation;

  Future<void> _enqueue(Future<void> Function() operation) {
    final write = _writes.then((_) => operation());
    _writes = write.onError((_, _) {});
    return _writes;
  }
}
