import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';

import '../../app/app_routes.dart';
import '../../core/auth/session_controller.dart';
import '../../core/services/android_firebase_messaging.dart';

enum PushDestination {
  order(AppRoutes.orderDetail, 'orderId', 'order_id', 'View order'),
  offer(AppRoutes.offerDetail, 'offerId', 'offer_id', 'View offer'),
  shopVerification(AppRoutes.shopVerification, '', '', 'View status');

  const PushDestination(
    this.route,
    this.argument,
    this.payloadKey,
    this.actionLabel,
  );

  final String route;
  final String argument;
  final String payloadKey;
  final String actionLabel;
}

class NotificationPush {
  const NotificationPush({
    required this.notificationId,
    required this.recipientId,
    required this.referenceId,
    required this.destination,
    required this.body,
  });

  /// Zero for a shop verification push without an inbox entry.
  final int notificationId;
  final int? recipientId;
  final int referenceId;
  final PushDestination destination;
  final String body;

  static NotificationPush? fromMessage(RemoteMessage message) {
    final data = message.data;
    const shopChanged = 'shop_verification_changed';
    if (data['type'] == shopChanged || data['event'] == shopChanged) {
      return NotificationPush(
        notificationId: int.tryParse('${data['notification_id']}') ?? 0,
        recipientId: int.tryParse('${data['recipient_user_id']}'),
        referenceId: int.tryParse('${data['reference_id']}') ?? 0,
        destination: PushDestination.shopVerification,
        body:
            message.notification?.body ??
            'Your shop verification status has changed.',
      );
    }
    final destination = switch ((
      data['type'],
      data['event'],
      data['reference_type'],
    )) {
      ('order', 'order_status_changed', 'order') => PushDestination.order,
      ('offer', 'offer_available', 'offer') => PushDestination.offer,
      _ => null,
    };
    if (destination == null) return null;

    final referenceId = int.tryParse('${data['reference_id']}');
    final notificationId = int.tryParse('${data['notification_id']}');
    final recipientId = int.tryParse('${data['recipient_user_id']}');
    if (referenceId == null ||
        referenceId <= 0 ||
        int.tryParse('${data[destination.payloadKey]}') != referenceId ||
        notificationId == null ||
        notificationId <= 0 ||
        recipientId == null ||
        recipientId <= 0) {
      return null;
    }

    return NotificationPush(
      notificationId: notificationId,
      recipientId: recipientId,
      referenceId: referenceId,
      destination: destination,
      body:
          message.notification?.body ??
          switch (destination) {
            PushDestination.order => 'Your order status has changed.',
            PushDestination.offer => 'A new offer is available.',
            PushDestination.shopVerification =>
              'Your shop verification status has changed.',
          },
    );
  }
}

/// Routes customer pushes after the live session and root navigator are ready.
class PushCoordinator extends NavigatorObserver {
  PushCoordinator({
    required SessionState Function() readSession,
    required void Function(NotificationPush) onForeground,
    required void Function(NotificationPush) onOpen,
    bool Function()? shopVerificationRequired,
  }) : _readSession = readSession,
       _shopVerificationRequired = shopVerificationRequired,
       _onForeground = onForeground,
       _onOpen = onOpen;

  final SessionState Function() _readSession;
  final bool Function()? _shopVerificationRequired;
  final void Function(NotificationPush) _onForeground;
  final void Function(NotificationPush) _onOpen;
  final Set<int> _opened = {};
  final Set<int> _shownInForeground = {};
  Route<dynamic>? _topRoute;
  NotificationPush? _pending;
  StreamSubscription<RemoteMessage>? _tapSubscription;
  StreamSubscription<RemoteMessage>? _foregroundSubscription;
  bool _starting = false;
  bool _scheduled = false;
  bool _disposed = false;

  bool get _routeReady =>
      _topRoute != null &&
      !const {
        AppRoutes.splash,
        AppRoutes.offline,
        AppRoutes.welcome,
        AppRoutes.login,
        AppRoutes.register,
        AppRoutes.sessionExpired,
        AppRoutes.forgotPassword,
        AppRoutes.resetPassword,
      }.contains(_topRoute!.settings.name);

  Future<void> start() async {
    if (_starting || _disposed || _tapSubscription != null) return;
    _starting = true;
    try {
      final messaging = await getAndroidFirebaseMessaging();
      if (_disposed) return;
      _tapSubscription = FirebaseMessaging.onMessageOpenedApp.listen((message) {
        final push = NotificationPush.fromMessage(message);
        if (push != null) open(push);
      });
      _foregroundSubscription = FirebaseMessaging.onMessage.listen((message) {
        final push = NotificationPush.fromMessage(message);
        if (push != null) foreground(push);
      });
      final initial = await messaging.getInitialMessage();
      final push = initial == null
          ? null
          : NotificationPush.fromMessage(initial);
      if (push != null && _pending == null) open(push);
    } catch (_) {
      // Firebase availability must not affect startup or order access.
    } finally {
      _starting = false;
    }
  }

  void foreground(NotificationPush push) {
    if (_disposed ||
        !_routeReady ||
        !_matchesSession(push) ||
        !_enabled(push) ||
        !_remember(_shownInForeground, push.notificationId)) {
      return;
    }
    _onForeground(push);
  }

  void open(NotificationPush push) {
    if (_disposed || _opened.contains(push.notificationId)) return;
    final session = _readSession();
    if (session.user != null && !_matchesSession(push)) return;

    _pending = push;
    _scheduleOpen();
  }

  void sessionChanged(SessionState? previous, SessionState next) {
    if (previous?.isAuthenticated == true && previous?.token != next.token) {
      _pending = null;
      _shownInForeground.clear();
    }
    _scheduleOpen();
  }

  @override
  void didChangeTop(Route<dynamic> topRoute, Route<dynamic>? previousTopRoute) {
    _topRoute = topRoute;
    _scheduleOpen();
  }

  void _scheduleOpen() {
    if (_scheduled || _disposed || _pending == null) return;
    _scheduled = true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scheduled = false;
      final push = _pending;
      final nav = navigator;
      if (_disposed || push == null || nav == null || !nav.mounted) return;
      final session = _readSession();
      if (session.user != null && !_matchesSession(push)) {
        _pending = null;
        return;
      }
      if (!_routeReady || !_matchesSession(push)) return;

      _pending = null;
      if (!_enabled(push)) return;
      if (!_remember(_opened, push.notificationId)) return;
      _onOpen(push);

      final current = _topRoute?.settings;
      final args = current?.arguments;
      final destination = push.destination;
      final isShop = destination == PushDestination.shopVerification;
      final routeArgs = isShop
          ? null
          : {destination.argument: '${push.referenceId}'};
      if (current?.name == destination.route &&
          (isShop ||
              args is Map &&
                  '${args[destination.argument]}' == '${push.referenceId}')) {
        unawaited(
          nav.pushReplacementNamed<void, void>(
            destination.route,
            arguments: routeArgs,
          ),
        );
      } else {
        unawaited(nav.pushNamed<void>(destination.route, arguments: routeArgs));
      }
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  bool _matchesSession(NotificationPush push) {
    final session = _readSession();
    if (!session.isAuthenticated || session.user == null) return false;
    return push.recipientId == null || session.user!.id == push.recipientId;
  }

  bool _enabled(NotificationPush push) =>
      push.destination != PushDestination.shopVerification ||
      (_shopVerificationRequired?.call() ?? true);

  bool _remember(Set<int> ids, int id) {
    if (id <= 0) return true;
    if (!ids.add(id)) return false;
    if (ids.length > 64) ids.remove(ids.first);
    return true;
  }

  void dispose() {
    _disposed = true;
    unawaited(_tapSubscription?.cancel());
    unawaited(_foregroundSubscription?.cancel());
  }
}
