import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';
import 'package:nankana_distributers_mobile/core/auth/token_storage.dart';
import 'package:nankana_distributers_mobile/core/config/app_config.dart';
import 'package:nankana_distributers_mobile/core/network/api_client.dart';
import 'package:nankana_distributers_mobile/core/network/api_endpoints.dart';
import 'package:nankana_distributers_mobile/core/network/auth_interceptor.dart';
import 'package:nankana_distributers_mobile/features/cart/cart_controller.dart';
import 'package:nankana_distributers_mobile/features/cart/data/cart_api.dart';
import 'package:nankana_distributers_mobile/features/cart/models/cart_models.dart';

void main() {
  const config = AppConfig(
    apiBaseUrl: 'https://nankanadistributors.com/api/v1',
    appUrl: 'https://nankanadistributors.com',
  );

  group('guest (local) cart', () {
    test('increment and decrement update quantities locally', () async {
      final cart = CartController(isAuthenticated: () => false);

      await cart.incrementProduct(
        productId: '42',
        name: 'Nido',
        unitPrice: 799,
        imageAsset: 'asset',
      );
      await cart.incrementProduct(
        productId: '42',
        name: 'Nido',
        unitPrice: 799,
        imageAsset: 'asset',
      );
      expect(cart.quantityFor('42'), 2);
      expect(cart.subtotal, 1598);

      await cart.decrementProduct('42');
      expect(cart.quantityFor('42'), 1);

      await cart.decrementProduct('42');
      expect(cart.isEmpty, isTrue);
    });

    test(
      'stores carton metadata but keeps the cart quantity in pieces',
      () async {
        final cart = CartController(isAuthenticated: () => false);

        final message = await cart.setQuantity(
          productId: '42',
          name: 'Nido',
          unitPrice: 100,
          imageAsset: 'asset',
          unitLabel: '200ml',
          quantity: 24,
          maxStock: 30,
          itemsPerCarton: 12,
          packLabel: 'Carton',
        );

        expect(message, isNull);
        expect(cart.quantityFor('42'), 24);
        expect(cart.items.single.itemsPerCarton, 12);
        expect(cart.items.single.packLabel, 'Carton');
        expect(cart.subtotal, 2400);
      },
    );

    test(
      'rejects a second carton when 24 pieces exceeds stock of 23',
      () async {
        final cart = CartController(isAuthenticated: () => false);

        final message = await cart.setQuantity(
          productId: '42',
          name: 'Nido',
          unitPrice: 100,
          imageAsset: 'asset',
          quantity: 24,
          maxStock: 23,
          itemsPerCarton: 12,
          packLabel: 'Carton',
        );

        expect(message, 'Only 23 pieces of Nido are available.');
        expect(cart.isEmpty, isTrue);
      },
    );

    test('treats limited stock as a checkout-blocking cart error', () {
      final cart = CartController(
        isAuthenticated: () => false,
        initialMode: CartDemoMode.stockErrors,
      );

      expect(cart.hasBlockingErrors, isTrue);
    });

    test(
      'estimates delivery fee from settings when below free threshold',
      () async {
        final cart = CartController(
          isAuthenticated: () => false,
          freeDeliveryMinAmount: () => 1000,
          deliveryCharges: () => 150,
        );

        await cart.incrementProduct(
          productId: '42',
          name: 'Nido',
          unitPrice: 799,
          imageAsset: 'asset',
        );

        expect(cart.subtotal, 799);
        expect(cart.deliveryFee, 150);
        expect(cart.deliveryIsFree, isFalse);
        expect(cart.taxAmount, 4.75);
        expect(cart.checkoutTotal, 953.75);
      },
    );

    test('estimates free delivery from settings when threshold met', () async {
      final cart = CartController(
        isAuthenticated: () => false,
        freeDeliveryMinAmount: () => 1000,
        deliveryCharges: () => 150,
      );

      await cart.incrementProduct(
        productId: '42',
        name: 'Nido',
        unitPrice: 799,
        imageAsset: 'asset',
      );
      await cart.incrementProduct(
        productId: '42',
        name: 'Nido',
        unitPrice: 799,
        imageAsset: 'asset',
      );

      expect(cart.subtotal, 1598);
      expect(cart.deliveryFee, 0);
      expect(cart.deliveryIsFree, isTrue);
      expect(cart.taxAmount, 7.99);
      expect(cart.checkoutTotal, 1605.99);
    });
  });

  group('authenticated cart', () {
    late Dio dio;
    late DioAdapter adapter;
    late CartApi api;
    late bool authenticated;

    setUp(() {
      authenticated = true;
      final storage = MemoryTokenStorage();
      // ignore: discarded_futures
      storage.writeToken('tok');
      dio = ApiClient.createDio(
        config: config,
        authInterceptor: AuthInterceptor(
          tokenStorage: storage,
          onUnauthorized: () async {},
        ),
      );
      adapter = DioAdapter(dio: dio);
      api = CartApi(
        client: ApiClient(dio: dio, config: config),
        config: config,
      );
    });

    Map<String, dynamic> serverCart({
      required String subtotal,
      required String deliveryCharges,
      required String grandTotal,
      required bool freeDeliveryApplied,
      required int quantity,
      int freeDeliveryMinAmount = 1000,
      String taxPercent = '0.00',
      String taxAmount = '0.00',
    }) {
      return {
        'success': true,
        'data': {
          'id': 1,
          'subtotal': subtotal,
          'delivery_charges': deliveryCharges,
          'tax_percent': taxPercent,
          'tax_amount': taxAmount,
          'grand_total': grandTotal,
          'free_delivery_applied': freeDeliveryApplied,
          'free_delivery_min_amount': freeDeliveryMinAmount,
          'items': [
            {
              'id': 10,
              'product_id': 42,
              'quantity': quantity,
              'price': '799.00',
              'line_total': subtotal,
              'product': {
                'id': 42,
                'name': 'Nido',
                'sku_code': 'NIDO',
                'image': 'p.jpg',
                'unit': 'unit',
                'stock_quantity': 12,
                'in_stock': true,
                'items_per_carton': 12,
                'pack_label': 'Carton',
              },
            },
          ],
        },
      };
    }

    test(
      'incrementProduct posts +1 and replaces state from response',
      () async {
        adapter.onPost(
          ApiEndpoints.cartItems,
          (server) => server.reply(
            201,
            serverCart(
              subtotal: '799.00',
              deliveryCharges: '0.00',
              taxPercent: '0.50',
              taxAmount: '4.00',
              grandTotal: '803.00',
              freeDeliveryApplied: false,
              quantity: 1,
            ),
          ),
          data: {'product_id': 42, 'quantity': 1},
        );

        final cart = CartController(
          api: api,
          isAuthenticated: () => authenticated,
          freeDeliveryMinAmount: () => 1000,
          deliveryCharges: () => 150,
        );

        final message = await cart.incrementProduct(
          productId: '42',
          name: 'Nido',
          unitPrice: 799,
          imageAsset: 'local',
        );

        expect(message, isNull);
        expect(cart.items.single.id, '10');
        expect(cart.quantityFor('42'), 1);
        expect(cart.subtotal, 799);
        expect(cart.deliveryFee, 0);
        expect(cart.deliveryIsFree, isFalse);
        expect(cart.taxPercent, 0.5);
        expect(cart.taxAmount, 4);
        expect(cart.checkoutTotal, 803);
      },
    );

    test(
      'authenticated snapshot drives delivery fee over local settings',
      () async {
        adapter.onPost(
          ApiEndpoints.cartItems,
          (server) => server.reply(
            201,
            serverCart(
              subtotal: '799.00',
              deliveryCharges: '150.00',
              grandTotal: '949.00',
              freeDeliveryApplied: false,
              quantity: 1,
              freeDeliveryMinAmount: 1000,
            ),
          ),
          data: {'product_id': 42, 'quantity': 1},
        );

        final cart = CartController(
          api: api,
          isAuthenticated: () => authenticated,
          // Deliberately wrong local settings — server snapshot must win.
          freeDeliveryMinAmount: () => 5000,
          deliveryCharges: () => 250,
        );

        await cart.incrementProduct(
          productId: '42',
          name: 'Nido',
          unitPrice: 799,
          imageAsset: 'local',
        );

        expect(cart.freeDeliveryMinAmount, 1000);
        expect(cart.deliveryFee, 150);
        expect(cart.checkoutTotal, 949);
      },
    );

    test('setQuantity uses update when line already exists', () async {
      final cart = CartController(
        api: api,
        isAuthenticated: () => authenticated,
      );

      // Seed local state that mirrors a fetched cart line.
      adapter.onPost(
        ApiEndpoints.cartItems,
        (server) => server.reply(
          201,
          serverCart(
            subtotal: '799.00',
            deliveryCharges: '150.00',
            grandTotal: '949.00',
            freeDeliveryApplied: false,
            quantity: 1,
          ),
        ),
        data: {'product_id': 42, 'quantity': 1},
      );
      await cart.incrementProduct(
        productId: '42',
        name: 'Nido',
        unitPrice: 799,
        imageAsset: 'x',
      );

      adapter.onPatch(
        ApiEndpoints.cartItem(10),
        (server) => server.reply(
          200,
          serverCart(
            subtotal: '2397.00',
            deliveryCharges: '0.00',
            grandTotal: '2397.00',
            freeDeliveryApplied: true,
            quantity: 3,
          ),
        ),
        data: {'quantity': 3},
      );

      final message = await cart.setQuantity(
        productId: '42',
        name: 'Nido',
        unitPrice: 799,
        imageAsset: 'x',
        quantity: 3,
      );
      expect(message, isNull);
      expect(cart.quantityFor('42'), 3);
      expect(cart.subtotal, 2397);
      expect(cart.deliveryFee, 0);
      expect(cart.deliveryIsFree, isTrue);
      expect(cart.checkoutTotal, 2397);
    });

    test(
      'authenticated cart rejects over-stock quantity before an API call',
      () async {
        final cart = CartController(
          api: api,
          isAuthenticated: () => authenticated,
        );

        final message = await cart.setQuantity(
          productId: '42',
          name: 'Nido',
          unitPrice: 799,
          imageAsset: 'x',
          quantity: 24,
          maxStock: 23,
          itemsPerCarton: 12,
          packLabel: 'Carton',
        );

        expect(message, 'Only 23 pieces of Nido are available.');
        expect(cart.isEmpty, isTrue);
        expect(adapter.history, isEmpty);
      },
    );

    test('a rejected guest line is kept and the others still merge', () async {
      authenticated = false;
      final cart = CartController(
        api: api,
        isAuthenticated: () => authenticated,
      );
      for (final id in ['7', '42']) {
        await cart.incrementProduct(
          productId: id,
          name: 'Item $id',
          unitPrice: 799,
          imageAsset: 'x',
        );
      }

      adapter.onPost(
        ApiEndpoints.cartItems,
        (server) =>
            server.reply(422, {'success': false, 'message': 'Out of stock'}),
        data: {'product_id': 7, 'quantity': 1},
      );
      final merged = serverCart(
        subtotal: '799.00',
        deliveryCharges: '0.00',
        grandTotal: '799.00',
        freeDeliveryApplied: false,
        quantity: 1,
      );
      adapter.onPost(
        ApiEndpoints.cartItems,
        (server) => server.reply(201, merged),
        data: {'product_id': 42, 'quantity': 1},
      );
      adapter.onGet(ApiEndpoints.cart, (server) => server.reply(200, merged));

      authenticated = true;
      await cart.onAuthenticated();

      expect(cart.quantityFor('42'), 1);
      expect(cart.quantityFor('7'), 1);
      expect(cart.items.last.status, CartLineStatus.notAdded);
      expect(cart.hasBlockingErrors, isTrue);
      expect(cart.syncError, 'Out of stock');

      await cart.removeLine('local-7');
      expect(cart.quantityFor('7'), 0);
      expect(cart.hasBlockingErrors, isFalse);
    });
  });
}
