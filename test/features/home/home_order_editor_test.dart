import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nankana_distributers_mobile/features/home/models/home_models.dart';
import 'package:nankana_distributers_mobile/features/home/widgets/home_order_editor.dart';

void main() {
  const section = HomeSection(
    id: 17,
    type: HomeSectionType.promoSlider,
    title: 'Promotions',
    slides: [
      HomeSlide(id: 5, title: 'First', imageAsset: ''),
      HomeSlide(id: 6, title: 'Second', imageAsset: ''),
    ],
  );

  testWidgets('horizontal drag keeps a draft until Save is tapped', (
    tester,
  ) async {
    List<int>? saved;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: HomeOrderEditor(
            section: section,
            onSave: (ids) async => saved = ids,
          ),
        ),
      ),
    );

    final firstHandle = find.byType(ReorderableDelayedDragStartListener).first;
    final drag = await tester.startGesture(tester.getCenter(firstHandle));
    await tester.pump(const Duration(milliseconds: 550));
    await drag.moveBy(const Offset(35, 0));
    await tester.pump();
    await drag.moveBy(const Offset(80, 0));
    await tester.pumpAndSettle();
    await drag.up();
    await tester.pumpAndSettle();
    expect(
      tester.getCenter(find.text('Second')).dx,
      lessThan(tester.getCenter(find.text('First')).dx),
    );
    expect(saved, isNull);

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(saved, [6, 5]);
  });
}
