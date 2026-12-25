import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nankana_distributers_mobile/app/app_routes.dart';
import 'package:nankana_distributers_mobile/core/auth/session_controller.dart';
import 'package:nankana_distributers_mobile/core/models/user.dart';
import 'package:nankana_distributers_mobile/features/notifications/push_coordinator.dart';

const _push = NotificationPush(
  notificationId: 11,
  recipientId: 7,
  referenceId: 42,
  destination: PushDestination.order,
  body: 'Your order has been packed.',
);

SessionState _signedIn(int id) => SessionState(
  status: SessionStatus.authenticated,
  token: 'session-$id',
  user: User(id: id, name: 'Customer', phone: '', status: 'active'),
);

void main() {
  test('only accepts complete order-status messages', () {
    const data = {
      'type': 'order',
      'event': 'order_status_changed',
      'reference_type': 'order',
      'reference_id': '42',
      'order_id': '42',
      'notification_id': '11',
      'recipient_user_id': '7',
    };

    final push = NotificationPush.fromMessage(const RemoteMessage(data: data));
    expect(push?.referenceId, 42);
    expect(push?.recipientId, 7);
    expect(push?.notificationId, 11);

    for (final invalid in [
      {'type': 'payment'},
      {'event': 'order_created'},
      {'order_id': '43'},
      {'recipient_user_id': ''},
      {'notification_id': '-1'},
    ]) {
      expect(
        NotificationPush.fromMessage(
          RemoteMessage(data: {...data, ...invalid}),
        ),
        isNull,
      );
    }
  });

  testWidgets('opens the selected offer for its intended customer', (
    tester,
  ) async {
    final key = GlobalKey<NavigatorState>();
    final opened = <int>[];
    final coordinator = PushCoordinator(
      readSession: () => _signedIn(7),
      onForeground: (_) {},
      onOpen: (push) => opened.add(push.notificationId),
    );
    addTearDown(coordinator.dispose);
    await tester.pumpWidget(_app(key, coordinator));
    key.currentState!.pushReplacementNamed<void, void>(AppRoutes.home);
    await tester.pumpAndSettle();

    const data = {
      'type': 'offer',
      'event': 'offer_available',
      'reference_type': 'offer',
      'reference_id': '73',
      'offer_id': '73',
      'notification_id': '19',
      'recipient_user_id': '7',
    };
    final push = NotificationPush.fromMessage(const RemoteMessage(data: data))!;
    expect(push.destination.actionLabel, 'View offer');
    expect(
      NotificationPush.fromMessage(
        RemoteMessage(data: {...data, 'offer_id': '74'}),
      ),
      isNull,
    );
    coordinator.open(push);
    await tester.pumpAndSettle();
    expect(opened, [19]);
    expect(find.text('Offer 73'), findsOneWidget);
  });

  testWidgets('a cold-start tap waits for authentication and the home screen', (
    tester,
  ) async {
    var session = const SessionState(status: SessionStatus.unknown);
    final opened = <int>[];
    final key = GlobalKey<NavigatorState>();
    final coordinator = PushCoordinator(
      readSession: () => session,
      onForeground: (_) {},
      onOpen: (push) => opened.add(push.notificationId),
    );
    addTearDown(coordinator.dispose);
    await tester.pumpWidget(_app(key, coordinator));

    coordinator.open(_push);
    await tester.pumpAndSettle();
    expect(opened, isEmpty);

    final previous = session;
    session = _signedIn(7);
    coordinator.sessionChanged(previous, session);
    await tester.pumpAndSettle();
    expect(opened, isEmpty);

    key.currentState!.pushReplacementNamed<void, void>(AppRoutes.home);
    await tester.pumpAndSettle();
    expect(opened, [11]);
    expect(find.text('Order 42'), findsOneWidget);

    coordinator.open(_push);
    await tester.pumpAndSettle();
    expect(opened, [11]);
    key.currentState!.pop();
    await tester.pumpAndSettle();
    expect(find.text('Home'), findsOneWidget);
  });

  testWidgets('other accounts cannot open or display an order push', (
    tester,
  ) async {
    var session = _signedIn(8);
    final shown = <int>[];
    final opened = <int>[];
    final key = GlobalKey<NavigatorState>();
    final coordinator = PushCoordinator(
      readSession: () => session,
      onForeground: (push) => shown.add(push.notificationId),
      onOpen: (push) => opened.add(push.notificationId),
    );
    addTearDown(coordinator.dispose);
    await tester.pumpWidget(_app(key, coordinator));
    key.currentState!.pushReplacementNamed<void, void>(AppRoutes.home);
    await tester.pumpAndSettle();

    coordinator.foreground(_push);
    coordinator.open(_push);
    await tester.pumpAndSettle();
    expect(shown, isEmpty);
    expect(opened, isEmpty);

    final previous = session;
    session = _signedIn(7);
    coordinator.sessionChanged(previous, session);
    coordinator.foreground(_push);
    coordinator.foreground(_push);
    expect(shown, [11]);
    expect(opened, isEmpty);
    expect(find.text('Home'), findsOneWidget);
  });
}

Widget _app(GlobalKey<NavigatorState> key, PushCoordinator coordinator) {
  return MaterialApp(
    navigatorKey: key,
    navigatorObservers: [coordinator],
    onGenerateRoute: (settings) => MaterialPageRoute<void>(
      settings: settings,
      builder: (_) => Scaffold(
        body: Text(switch (settings.name) {
          AppRoutes.home => 'Home',
          AppRoutes.orderDetail =>
            'Order ${(settings.arguments as Map)['orderId']}',
          AppRoutes.offerDetail =>
            'Offer ${(settings.arguments as Map)['offerId']}',
          _ => 'Splash',
        }),
      ),
    ),
  );
}
