import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';
import 'package:nankana_distributers_mobile/core/auth/token_storage.dart';
import 'package:nankana_distributers_mobile/core/config/app_config.dart';
import 'package:nankana_distributers_mobile/core/network/api_client.dart';
import 'package:nankana_distributers_mobile/core/network/api_endpoints.dart';
import 'package:nankana_distributers_mobile/core/network/auth_interceptor.dart';
import 'package:nankana_distributers_mobile/features/orders/data/orders_api.dart';
import 'package:nankana_distributers_mobile/features/orders/models/order_models.dart';

void main() {
  late Dio dio;
  late DioAdapter adapter;
  late OrdersApi api;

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
    api = OrdersApi(ApiClient(dio: dio, config: config));
  });

  test('listOrders maps paginated summaries for status_group', () async {
    adapter.onGet(
      ApiEndpoints.orders,
      (server) => server.reply(200, {
        'success': true,
        'data': [
          {
            'id': 10,
            'order_number': 'ND-1001',
            'order_status': 'on_way',
            'payment_status': 'paid',
            'payment_method': 'jazzcash',
            'grand_total': '949.00',
            'items_count': 2,
            'created_at': '2023-10-24T10:30:00+00:00',
            'can_cancel': false,
          },
        ],
        'meta': {
          'current_page': 1,
          'last_page': 1,
          'per_page': 20,
          'total': 1,
        },
      }),
      queryParameters: {
        'status_group': 'current',
        'page': 1,
        'per_page': 20,
      },
    );

    final page = await api.listOrders(tab: OrderListTab.current);

    expect(page.items, hasLength(1));
    final order = page.items.single;
    expect(order.id, '10');
    expect(order.orderNumber, '#ND-1001');
    expect(order.fulfillment, FulfillmentStatus.onWay);
    expect(order.payment, PaymentChipStatus.paid);
    expect(order.itemCount, 2);
    expect(order.grandTotal, 949);
    expect(page.hasMorePages, isFalse);
  });

  test('getOrder maps detail items, timeline, and cancel window', () async {
    adapter.onGet(
      ApiEndpoints.order(10),
      (server) => server.reply(200, {
        'success': true,
        'data': {
          'id': 10,
          'order_number': 'ND-1001',
          'order_status': 'received',
          'payment_status': 'pending',
          'payment_method': 'jazzcash',
          'customer_name': 'Ali',
          'customer_phone': '03001234567',
          'delivery_address': 'House 1',
          'city': 'Lahore',
          'area': 'Model Town',
          'subtotal': '799.00',
          'delivery_charges': '150.00',
          'discount_amount': '0.00',
          'tax_percent': '0.50',
          'tax_amount': '4.00',
          'grand_total': '949.00',
          'refund_due': '12.50',
          'can_cancel': true,
          'cancellation_deadline': '2026-08-06T12:00:00+00:00',
          'created_at': '2026-08-06T11:55:00+00:00',
          'items': [
            {
              'id': 1,
              'product_id': 42,
              'product_name': 'Nido',
              'sku_code': 'NIDO',
              'quantity': 2,
              'unit_price': '399.50',
              'total_price': '799.00',
              'is_out_of_stock': true,
              'image': 'catalog/products/nido.jpg',
            },
          ],
          'status_logs': [
            {
              'id': 1,
              'old_status': null,
              'new_status': 'received',
              'note': null,
              'created_at': '2026-08-06T11:55:00+00:00',
            },
          ],
        },
      }),
    );

    final detail = await api.getOrder(10);

    expect(detail.id, '10');
    expect(detail.orderNumber, '#ND-1001');
    expect(detail.fulfillment, FulfillmentStatus.received);
    expect(detail.canPayNow, isTrue);
    expect(detail.canCancel, isTrue);
    expect(detail.isJazzCash, isTrue);
    expect(detail.items.single.name, 'Nido');
    expect(detail.items.single.qty, 2);
    expect(detail.items.single.productId, '42');
    expect(
      detail.items.single.imageAsset,
      'https://nankanadistributors.com/storage/catalog/products/nido.jpg',
    );
    expect(detail.deliveryName, 'Ali');
    expect(detail.deliveryAddress, contains('Model Town'));
    expect(detail.taxPercent, 0.5);
    expect(detail.tax, 4);
    expect(detail.refundDue, 12.5);
    expect(detail.items.single.isOutOfStock, isTrue);
    expect(detail.timeline, isNotEmpty);
    expect(detail.timeline.first.title, 'Just placed');
  });

  test('cancelOrder maps cancelled order', () async {
    adapter.onPost(
      ApiEndpoints.orderCancel(10),
      (server) => server.reply(200, {
        'success': true,
        'message': 'Order cancelled successfully.',
        'data': {
          'id': 10,
          'order_number': 'ND-1001',
          'order_status': 'cancelled',
          'payment_status': 'refunded',
          'payment_method': 'cod',
          'customer_name': 'Ali',
          'customer_phone': '03001234567',
          'delivery_address': 'House 1',
          'city': 'Lahore',
          'area': null,
          'subtotal': '799.00',
          'delivery_charges': '150.00',
          'discount_amount': '0.00',
          'grand_total': '949.00',
          'can_cancel': false,
          'created_at': '2026-08-06T11:55:00+00:00',
          'items': [],
          'status_logs': [
            {
              'id': 2,
              'new_status': 'cancelled',
              'note': 'Cancelled by customer',
              'created_at': '2026-08-06T11:58:00+00:00',
            },
          ],
        },
      }),
    );

    final detail = await api.cancelOrder(10);

    expect(detail.fulfillment, FulfillmentStatus.cancelled);
    expect(detail.payment, PaymentChipStatus.refunded);
    expect(detail.canCancel, isFalse);
    expect(detail.canPayNow, isFalse);
    expect(detail.timeline.first.title, 'Cancelled by customer');
  });

  test('getPaymentSnapshot maps payment fields', () async {
    adapter.onGet(
      ApiEndpoints.order(99),
      (server) => server.reply(200, {
        'success': true,
        'data': {
          'id': 99,
          'order_number': 'ND-1001',
          'payment_method': 'jazzcash',
          'payment_status': 'paid',
          'grand_total': '949.00',
        },
      }),
    );

    final snapshot = await api.getPaymentSnapshot(99);

    expect(snapshot.id, 99);
    expect(snapshot.orderNumber, 'ND-1001');
    expect(snapshot.isPaid, isTrue);
    expect(snapshot.grandTotal, 949);
  });

  test('formatCancelCountdown returns mm:ss while window open', () {
    final now = DateTime(2026, 8, 6, 12, 0, 0);
    final deadline = now.add(const Duration(minutes: 4, seconds: 52));
    expect(
      formatCancelCountdown(deadline, now: now),
      '04:52',
    );
    expect(formatCancelCountdown(now.subtract(const Duration(seconds: 1)), now: now), '');
  });
}
