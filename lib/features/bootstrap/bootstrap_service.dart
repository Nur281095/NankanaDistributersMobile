import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/auth/session_controller.dart';
import '../../core/network/api_exception.dart';
import '../../core/network/network_providers.dart';
import '../../core/settings/app_settings_controller.dart';
import '../account/data/device_providers.dart';
import '../auth/data/auth_controller.dart';

/// Where splash should navigate after bootstrap.
enum BootstrapDestination { offline, welcome, home, changePassword }

class BootstrapResult {
  const BootstrapResult(this.destination);

  final BootstrapDestination destination;
}

/// Splash bootstrap: connectivity → health → settings → session restore.
class BootstrapService {
  BootstrapService(this._ref);

  final Ref _ref;

  Future<BootstrapResult> run() async {
    final connectivity = _ref.read(connectivityServiceProvider);
    final hasInterface = await connectivity.hasNetworkInterface();
    if (!hasInterface) {
      return const BootstrapResult(BootstrapDestination.offline);
    }

    final health = await _ref.read(healthApiProvider).check();
    if (!health.isHealthy) {
      return const BootstrapResult(BootstrapDestination.offline);
    }

    try {
      await _ref.read(appSettingsControllerProvider.notifier).load();
    } on ApiException {
      return const BootstrapResult(BootstrapDestination.offline);
    }

    final session = _ref.read(sessionControllerProvider.notifier);
    await session.restore();

    final state = _ref.read(sessionControllerProvider);
    if (!state.isAuthenticated) {
      return const BootstrapResult(BootstrapDestination.welcome);
    }

    try {
      final user = await _ref.read(authControllerProvider).refreshProfile();
      // Best-effort device registration for returning sessions.
      unawaited(_ref.read(deviceRegistrationProvider).syncAfterLogin());
      return BootstrapResult(
        user.mustChangePassword
            ? BootstrapDestination.changePassword
            : BootstrapDestination.home,
      );
    } on UnauthorizedException {
      // Stale token on cold start → treat as guest, don't show session-expired.
      await session.clear(expired: false);
      return const BootstrapResult(BootstrapDestination.welcome);
    } on ForbiddenException {
      await session.clear(expired: false);
      return const BootstrapResult(BootstrapDestination.welcome);
    } on NetworkException {
      // Settings already loaded; allow offline-ish continue with cached token.
      return const BootstrapResult(BootstrapDestination.home);
    } on ApiException {
      await session.clear(expired: false);
      return const BootstrapResult(BootstrapDestination.welcome);
    }
  }
}

final bootstrapServiceProvider = Provider<BootstrapService>((ref) {
  return BootstrapService(ref);
});
