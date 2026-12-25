import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nankana_distributers_mobile/core/widgets/navigation/app_top_bar.dart';

void main() {
  testWidgets('shows the unread count on the notification bell', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(appBar: AppHomeTopBar(notificationCount: 12)),
      ),
    );
    expect(find.text('12'), findsOneWidget);
    expect(find.byTooltip('Notifications, 12 unread'), findsOneWidget);
  });

  testWidgets('caps large counts and hides the badge when empty', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(appBar: AppHomeTopBar(notificationCount: 100)),
      ),
    );
    expect(find.text('99+'), findsOneWidget);
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(appBar: AppHomeTopBar())),
    );
    expect(find.text('99+'), findsNothing);
    expect(find.byTooltip('Notifications'), findsOneWidget);
  });
}
