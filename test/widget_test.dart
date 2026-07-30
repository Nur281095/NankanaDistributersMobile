import 'package:flutter_test/flutter_test.dart';

import 'package:nankana_distributers_mobile/main.dart';

void main() {
  testWidgets('App boots on splash then reaches welcome', (WidgetTester tester) async {
    await tester.pumpWidget(const NankanaApp());
    await tester.pump();

    expect(find.text('Nankana Distributors'), findsWidgets);

    // Splash auto-advances after ~1.6s.
    await tester.pump(const Duration(milliseconds: 1700));
    await tester.pump();

    expect(find.text('Login'), findsOneWidget);
    expect(find.text('Continue as guest'), findsOneWidget);
  });
}
