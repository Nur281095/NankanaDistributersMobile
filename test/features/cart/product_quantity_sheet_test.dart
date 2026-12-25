import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nankana_distributers_mobile/features/cart/widgets/product_quantity_sheet.dart';

void main() {
  testWidgets(
    'blocks a second 12-piece carton when only 23 pieces are in stock',
    (tester) async {
      int? result;

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: ElevatedButton(
                onPressed: () async {
                  result = await showModalBottomSheet<int>(
                    context: context,
                    isScrollControlled: true,
                    builder: (_) => const ProductQuantitySheet(
                      productName: 'Nido 200ml',
                      unitLabel: '200ml',
                      initialQuantity: 0,
                      stockQuantity: 23,
                      itemsPerCarton: 12,
                      packLabel: 'Carton',
                    ),
                  );
                },
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(ProductQuantitySheet.packIncrementKey));
      await tester.pump();

      expect(find.text('12 pieces selected'), findsOneWidget);
      final packIncrement = tester.widget<IconButton>(
        find.byKey(ProductQuantitySheet.packIncrementKey),
      );
      expect(packIncrement.onPressed, isNull);

      for (var i = 0; i < 11; i++) {
        await tester.tap(find.byKey(ProductQuantitySheet.itemIncrementKey));
        await tester.pump();
      }

      expect(find.text('23 pieces selected'), findsOneWidget);
      final itemIncrement = tester.widget<IconButton>(
        find.byKey(ProductQuantitySheet.itemIncrementKey),
      );
      expect(itemIncrement.onPressed, isNull);

      await tester.tap(find.text('Add to cart'));
      await tester.pumpAndSettle();

      expect(result, 23);
    },
  );

  testWidgets('hides pack controls for a retail-only product', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: ProductQuantitySheet(
            productName: 'Retail item',
            unitLabel: 'piece',
            initialQuantity: 0,
            stockQuantity: 5,
          ),
        ),
      ),
    );

    expect(find.text('Item'), findsOneWidget);
    expect(find.text('Carton'), findsNothing);
    expect(find.byKey(ProductQuantitySheet.packIncrementKey), findsNothing);
  });
}
