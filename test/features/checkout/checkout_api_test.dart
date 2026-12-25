import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';
import 'package:nankana_distributers_mobile/core/auth/token_storage.dart';
import 'package:nankana_distributers_mobile/core/config/app_config.dart';
import 'package:nankana_distributers_mobile/core/network/api_client.dart';
import 'package:nankana_distributers_mobile/core/network/api_endpoints.dart';
import 'package:nankana_distributers_mobile/core/network/auth_interceptor.dart';
import 'package:nankana_distributers_mobile/features/checkout/data/checkout_api.dart';
import 'package:nankana_distributers_mobile/features/checkout/models/checkout_models.dart';

void main() {
  late Dio dio;
  late DioAdapter adapter;
  late CheckoutApi api;

  const config = AppConfig(
    apiBaseUrl: 'https://nankanadistributors.com/api/v1',
    appUrl: 'https://nankanadistributors.com',
  );

  setUp(() {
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
    api = CheckoutApi(
      ApiClient(dio: dio, config: config),
      config: config,
    );
  });

  test('fetchSummary maps totals and line items', () async {
    adapter.onPost(
      ApiEndpoints.checkoutSummary,
      (server) => server.reply(200, {
        'success': true,
        'data': {
          'subtotal': '799.00',
          'delivery_charges': '150.00',
          'discount_amount': '0.00',
          'tax_percent': '0.50',
          'tax_amount': '4.00',
          'grand_total': '803.00',
          'free_delivery_applied': false,
          'min_order_amount': '500.00',
          'min_order_met': true,
          'currency': 'PKR',
          'payment_method': 'cod',
          'delivery': {
            'name': 'Ali',
            'phone': '03001234567',
            'address': 'House 1',
            'city': 'Lahore',
            'area': 'Model Town',
          },
          'items': [
            {
              'product_id': 42,
              'product_name': 'Nido',
              'sku_code': 'NIDO',
              'quantity': 1,
              'unit_price': '799.00',
              'original_unit_price': '1000.00',
              'line_total': '799.00',
              'image': 'catalog/products/nido.jpg',
            },
          ],
        },
      }),
      data: {'payment_method': 'cod', 'address_id': 3},
    );

    final summary = await api.fetchSummary(
      const CheckoutRequest.authenticated(
        paymentMethod: PaymentMethod.cod,
        addressId: '3',
      ),
    );

    expect(summary.totals.subtotal, 799);
    expect(summary.totals.delivery, 150);
    expect(summary.totals.taxPercent, 0.5);
    expect(summary.totals.tax, 4);
    expect(summary.totals.grandTotal, 803);
    expect(summary.totals.minOrderMet, isTrue);
    expect(summary.items.single.name, 'Nido');
    expect(summary.items.single.productId, '42');
    expect(summary.items.single.originalUnitPrice, 1000);
    expect(
      summary.items.single.imageAsset,
      'https://nankanadistributors.com/storage/catalog/products/nido.jpg',
    );
  });

  test('placeOrder maps created order payload', () async {
    adapter.onPost(
      ApiEndpoints.checkoutPlaceOrder,
      (server) => server.reply(201, {
        'success': true,
        'message': 'Order placed successfully.',
        'data': {
          'id': 99,
          'order_number': 'ND-1001',
          'grand_total': '949.00',
          'payment_method': 'cod',
          'payment_status': 'cod_pending',
          'order_status': 'received',
        },
      }),
      data: {
        'payment_method': 'cod',
        'name': 'Guest',
        'phone': '03001112233',
        'address': 'Street 1',
        'city': 'Lahore',
        'items': [
          {'product_id': 42, 'quantity': 1},
        ],
      },
    );

    final order = await api.placeOrder(
      const CheckoutRequest.guest(
        paymentMethod: PaymentMethod.cod,
        name: 'Guest',
        phone: '03001112233',
        address: 'Street 1',
        city: 'Lahore',
        items: [CheckoutGuestItem(productId: '42', quantity: 1)],
      ),
    );

    expect(order.id, '99');
    expect(order.orderNumber, 'ND-1001');
    expect(order.grandTotal, 949);
  });

  test('authenticated request omits items and uses address_id', () {
    final json = const CheckoutRequest.authenticated(
      paymentMethod: PaymentMethod.jazzcash,
      addressId: '7',
      notes: 'Call first',
    ).toJson();

    expect(json['payment_method'], 'jazzcash');
    expect(json['address_id'], 7);
    expect(json['notes'], 'Call first');
    expect(json.containsKey('items'), isFalse);
  });
}
