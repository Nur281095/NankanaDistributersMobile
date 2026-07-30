// Basic smoke test verifying the app boots and renders the Phase 0
// component library preview screen without throwing.

import 'package:flutter_test/flutter_test.dart';

import 'package:nankana_distributers_mobile/main.dart';

void main() {
  testWidgets('App boots and shows the component library preview', (WidgetTester tester) async {
    await tester.pumpWidget(const NankanaApp());
    // Avoid pumpAndSettle: the preview screen intentionally includes a
    // "Processing..." button with an indeterminate CircularProgressIndicator,
    // which animates forever and would make pumpAndSettle time out.
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Component Library'), findsOneWidget);
    expect(find.text('Nankana Distributors'), findsOneWidget);
  });
}
