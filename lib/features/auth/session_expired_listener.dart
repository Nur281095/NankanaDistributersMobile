import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/app_navigator.dart';
import '../../app/app_routes.dart';
import '../../core/auth/session_controller.dart';

/// Watches session status and routes to [AppRoutes.sessionExpired] on 401.
///
/// Defers navigation by a frame so cold-start bootstrap can clear a stale
/// token to guest without flashing the session-expired screen.
class SessionExpiredListener extends ConsumerWidget {
  const SessionExpiredListener({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen<SessionState>(sessionControllerProvider, (previous, next) {
      if (next.status != SessionStatus.expired) return;
      if (previous?.status == SessionStatus.expired) return;

      WidgetsBinding.instance.addPostFrameCallback((_) {
        final latest = ref.read(sessionControllerProvider);
        if (latest.status != SessionStatus.expired) return;

        final navigator = appNavigatorKey.currentState;
        if (navigator == null) return;

        navigator.pushNamedAndRemoveUntil(
          AppRoutes.sessionExpired,
          (_) => false,
        );
      });
    });

    return child;
  }
}
