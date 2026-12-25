import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nankana_distributers_mobile/core/models/app_settings.dart';
import 'package:nankana_distributers_mobile/core/settings/app_settings_controller.dart';
import 'package:nankana_distributers_mobile/features/account/support_screen.dart';

void main() {
  testWidgets('opens the dialer only after a support number is selected', (
    tester,
  ) async {
    final launches = _recordLaunches(tester);
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: SupportScreen())),
    );

    const numbers = ['+923054139739', '+923084777086'];
    for (final number in numbers) {
      await tester.tap(find.text('Call Support'));
      await tester.pumpAndSettle();
      for (final option in numbers) {
        expect(find.widgetWithText(ListTile, option), findsOneWidget);
      }
      await tester.tap(find.widgetWithText(ListTile, number));
      await tester.pumpAndSettle();
    }

    await tester.tap(find.text('Call Support'));
    await tester.pumpAndSettle();
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pumpAndSettle();

    expect(launches, ['tel:+923054139739', 'tel:+923084777086']);
  });

  testWidgets('shows current support information and opens contact apps', (
    tester,
  ) async {
    final launches = _recordLaunches(tester);
    await tester.binding.setSurfaceSize(const Size(400, 1100));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appSettingsProvider.overrideWithValue(
            AppSettings.fromJson({
              'min_order_amount': 0,
              'support_email': 'old@example.com',
              'support_whatsapp': '03000000000',
            }),
          ),
        ],
        child: const MaterialApp(home: SupportScreen()),
      ),
    );

    expect(find.text('+923331777958'), findsOneWidget);
    expect(find.text('albasittradersnankanasahib@gmail.com'), findsOneWidget);
    expect(
      find.textContaining('12–24 hours in Nankana Sahib only'),
      findsOneWidget,
    );
    expect(find.textContaining('PKR 1,000'), findsOneWidget);
    expect(find.text('Monday – Sunday: 9:00 AM – 6:00 PM'), findsOneWidget);
    expect(find.text('Friday: Closed'), findsOneWidget);
    expect(find.text('Sunday: Closed'), findsNothing);

    await tester.tap(find.text('WhatsApp'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Email Us'));
    await tester.pumpAndSettle();

    expect(launches, [
      'whatsapp://send?phone=923331777958',
      'mailto:albasittradersnankanasahib@gmail.com',
    ]);
  });
}

List<String> _recordLaunches(WidgetTester tester) {
  const channel = MethodChannel('plugins.flutter.io/url_launcher');
  final messenger = tester.binding.defaultBinaryMessenger;
  final launches = <String>[];
  messenger.setMockMethodCallHandler(channel, (call) async {
    expect(call.method, 'launch');
    launches.add(call.arguments['url'] as String);
    return true;
  });
  addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
  return launches;
}
