import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app_navigator.dart';
import 'app/app_router.dart';
import 'app/app_routes.dart';
import 'core/auth/session_controller.dart';
import 'core/settings/app_settings_controller.dart';
import 'core/theme/theme.dart';
import 'core/theme/appearance_controller.dart';
import 'features/account/data/device_providers.dart';
import 'features/auth/data/auth_controller.dart';
import 'features/auth/session_expired_listener.dart';
import 'features/cart/cart_controller.dart';
import 'features/cart/data/cart_providers.dart';
import 'features/notifications/data/notifications_providers.dart';
import 'features/notifications/push_coordinator.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final initialAppearance = await loadAppearance();
  runApp(
    ProviderScope(
      overrides: [
        initialAppearanceProvider.overrideWithValue(initialAppearance),
      ],
      child: const NankanaApp(),
    ),
  );
}

class NankanaApp extends ConsumerStatefulWidget {
  const NankanaApp({super.key});

  @override
  ConsumerState<NankanaApp> createState() => _NankanaAppState();
}

class _NankanaAppState extends ConsumerState<NankanaApp> {
  late final AppLifecycleListener _lifecycle;
  late final PushCoordinator _push;
  final _messenger = GlobalKey<ScaffoldMessengerState>();

  bool get _android =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  @override
  void initState() {
    super.initState();
    _push = PushCoordinator(
      readSession: () => ref.read(sessionControllerProvider),
      onForeground: _showNotification,
      onOpen: (push) {
        _refreshShopStatus(push);
        unawaited(_markNotificationRead(push));
      },
      shopVerificationRequired: () =>
          ref.read(appSettingsProvider)?.shopVerificationRequired == true,
    );
    ref.listenManual(sessionControllerProvider, (previous, next) {
      _push.sessionChanged(previous, next);
      if (previous?.token != next.token) {
        _messenger.currentState?.clearSnackBars();
      }
    });
    if (_android) unawaited(_push.start());
    _lifecycle = AppLifecycleListener(
      onResume: () {
        if (!_android) return;
        unawaited(ref.read(deviceRegistrationProvider).refresh());
        unawaited(_push.start());
        if (ref.read(sessionControllerProvider).isAuthenticated) {
          unawaited(ref.read(unreadCountProvider.notifier).refresh());
        }
      },
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _push.dispose();
    super.dispose();
  }

  void _refreshShopStatus(NotificationPush push) {
    if (push.destination != PushDestination.shopVerification) return;
    // A failure only leaves the cached status stale.
    unawaited(
      ref
          .read(authControllerProvider)
          .refreshProfile()
          .then((_) {}, onError: (_) {}),
    );
  }

  void _showNotification(NotificationPush push) {
    _refreshShopStatus(push);
    unawaited(ref.read(unreadCountProvider.notifier).refresh());
    final messenger = _messenger.currentState;
    if (messenger == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(push.body),
          action: SnackBarAction(
            label: push.destination.actionLabel,
            onPressed: () => _push.open(push),
          ),
        ),
      );
  }

  Future<void> _markNotificationRead(NotificationPush push) async {
    final id = push.notificationId;
    if (id <= 0) return;
    try {
      await ref.read(notificationsApiProvider).markRead(id);
    } catch (_) {
      // Navigation still works if marking the inbox entry fails.
    }
    if (mounted) await ref.read(unreadCountProvider.notifier).refresh();
  }

  @override
  Widget build(BuildContext context) {
    // Read once — [CartScope] listens to [CartController] via InheritedNotifier.
    final cart = ref.read(cartControllerProvider);

    return CartScope(
      controller: cart,
      child: SessionExpiredListener(
        child: MaterialApp(
          title: 'Al Basit Traders',
          builder: (context, child) {
            final dark = Theme.of(context).brightness == Brightness.dark;
            return AnnotatedRegion<SystemUiOverlayStyle>(
              value: SystemUiOverlayStyle(
                statusBarColor: Colors.transparent,
                statusBarIconBrightness: dark
                    ? Brightness.light
                    : Brightness.dark,
                statusBarBrightness: dark ? Brightness.dark : Brightness.light,
                systemNavigationBarColor: AppPalette.of(
                  context,
                ).pageBackgroundCool,
                systemNavigationBarIconBrightness: dark
                    ? Brightness.light
                    : Brightness.dark,
              ),
              child: child ?? const SizedBox.shrink(),
            );
          },
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: ref.watch(appearanceProvider),
          navigatorKey: appNavigatorKey,
          navigatorObservers: [_push],
          scaffoldMessengerKey: _messenger,
          initialRoute: AppRoutes.splash,
          onGenerateRoute: onGenerateAppRoute,
        ),
      ),
    );
  }
}
