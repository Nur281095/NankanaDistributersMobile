import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';
import 'package:nankana_distributers_mobile/core/auth/token_storage.dart';
import 'package:nankana_distributers_mobile/core/config/app_config.dart';
import 'package:nankana_distributers_mobile/core/network/api_client.dart';
import 'package:nankana_distributers_mobile/core/network/api_endpoints.dart';
import 'package:nankana_distributers_mobile/core/network/api_exception.dart';
import 'package:nankana_distributers_mobile/core/network/auth_interceptor.dart';
import 'package:nankana_distributers_mobile/features/cart/data/cart_api.dart';
import 'package:nankana_distributers_mobile/features/cart/models/cart_models.dart';

void main() {
  late Dio dio;
  late DioAdapter adapter;
  late CartApi cartApi;

  const config = AppConfig(
    apiBaseUrl: 'https://nankanadistributors.com/api/v1',
    appUrl: 'https://nankanadistributors.com',
  );

  Map<String, dynamic> cartPayload({
    required int quantity,
    required String price,
    required String lineTotal,
    required String subtotal,
    String deliveryCharges = '0.00',
    String? grandTotal,
    bool freeDeliveryApplied = true,
    int freeDeliveryMinAmount = 1000,
    int stockQuantity = 20,
    bool inStock = true,
    int? itemsPerCarton = 12,
    String? packLabel = 'Carton',
  }) {
    return {
      'success': true,
      'message': null,
      'data': {
        'id': 9,
        'items_count': 1,
        'subtotal': subtotal,
        'delivery_charges': deliveryCharges,
        'grand_total': grandTotal ?? subtotal,
        'free_delivery_applied': freeDeliveryApplied,
        'free_delivery_min_amount': freeDeliveryMinAmount,
        'items': [
          {
            'id': 55,
            'product_id': 42,
            'quantity': quantity,
            'price': price,
            'line_total': lineTotal,
            'product': {
              'id': 42,
              'name': 'Nido Fortigrow',
              'sku_code': 'NIDO-400G',
              'image': 'catalog/products/nido.jpg',
              'unit': '900g',
              'stock_quantity': stockQuantity,
              'in_stock': inStock,
              'items_per_carton': itemsPerCarton,
              'pack_label': packLabel,
              'regular_price': price,
              'sale_price': null,
            },
          },
        ],
      },
    };
  }

  setUp(() {
    final storage = MemoryTokenStorage();
    // ignore: discarded_futures
    storage.writeToken('test-token');
    dio = ApiClient.createDio(
      config: config,
      authInterceptor: AuthInterceptor(
        tokenStorage: storage,
        onUnauthorized: () async {},
      ),
    );
    adapter = DioAdapter(dio: dio);
    cartApi = CartApi(
      client: ApiClient(dio: dio, config: config),
      config: config,
    );
  });

  test(
    'fetchCart maps items, prices, totals, and storage image URLs',
    () async {
      adapter.onGet(
        ApiEndpoints.cart,
        (server) => server.reply(
          200,
          cartPayload(
            quantity: 2,
            price: '799.00',
            lineTotal: '1598.00',
            subtotal: '1598.00',
            deliveryCharges: '0.00',
            grandTotal: '1598.00',
            freeDeliveryApplied: true,
            freeDeliveryMinAmount: 1000,
          ),
        ),
      );

      final cart = await cartApi.fetchCart();
      expect(cart.id, '9');
      expect(cart.subtotal, 1598);
      expect(cart.deliveryCharges, 0);
      expect(cart.grandTotal, 1598);
      expect(cart.freeDeliveryApplied, isTrue);
      expect(cart.freeDeliveryMinAmount, 1000);
      expect(cart.items, hasLength(1));
      final line = cart.items.single;
      expect(line.id, '55');
      expect(line.productId, '42');
      expect(line.quantity, 2);
      expect(line.unitPrice, 799);
      expect(line.status, CartLineStatus.ok);
      expect(line.itemsPerCarton, 12);
      expect(line.packLabel, 'Carton');
      expect(
        line.imageAsset,
        'https://nankanadistributors.com/storage/catalog/products/nido.jpg',
      );
    },
  );

  test('fetchCart maps charged delivery totals below free threshold', () async {
    adapter.onGet(
      ApiEndpoints.cart,
      (server) => server.reply(
        200,
        cartPayload(
          quantity: 1,
          price: '799.00',
          lineTotal: '799.00',
          subtotal: '799.00',
          deliveryCharges: '150.00',
          grandTotal: '949.00',
          freeDeliveryApplied: false,
        ),
      ),
    );

    final cart = await cartApi.fetchCart();
    expect(cart.subtotal, 799);
    expect(cart.deliveryCharges, 150);
    expect(cart.grandTotal, 949);
    expect(cart.freeDeliveryApplied, isFalse);
  });

  test('addItem posts product_id + quantity', () async {
    adapter.onPost(
      ApiEndpoints.cartItems,
      (server) => server.reply(
        201,
        cartPayload(
          quantity: 1,
          price: '799.00',
          lineTotal: '799.00',
          subtotal: '799.00',
        ),
      ),
      data: {'product_id': 42, 'quantity': 1},
    );

    final cart = await cartApi.addItem(productId: '42', quantity: 1);
    expect(cart.items.single.quantity, 1);
  });

  test('updateItem patches quantity', () async {
    adapter.onPatch(
      ApiEndpoints.cartItem(55),
      (server) => server.reply(
        200,
        cartPayload(
          quantity: 5,
          price: '799.00',
          lineTotal: '3995.00',
          subtotal: '3995.00',
        ),
      ),
      data: {'quantity': 5},
    );

    final cart = await cartApi.updateItem(cartItemId: '55', quantity: 5);
    expect(cart.items.single.quantity, 5);
    expect(cart.subtotal, 3995);
  });

  test('maps unavailable product stock state', () async {
    adapter.onGet(
      ApiEndpoints.cart,
      (server) => server.reply(
        200,
        cartPayload(
          quantity: 1,
          price: '799.00',
          lineTotal: '799.00',
          subtotal: '799.00',
          stockQuantity: 0,
          inStock: false,
        ),
      ),
    );

    final cart = await cartApi.fetchCart();
    expect(cart.items.single.status, CartLineStatus.unavailable);
  });

  test('stock error surfaces as ValidationException message', () async {
    adapter.onPost(
      ApiEndpoints.cartItems,
      (server) => server.reply(422, {
        'success': false,
        'message': 'Only 2 units of Nido Fortigrow are available.',
        'errors': null,
      }),
      data: {'product_id': 42, 'quantity': 10},
    );

    expect(
      () => cartApi.addItem(productId: '42', quantity: 10),
      throwsA(
        isA<ValidationException>().having(
          (e) => e.displayMessage,
          'displayMessage',
          'Only 2 units of Nido Fortigrow are available.',
        ),
      ),
    );
  });
}
