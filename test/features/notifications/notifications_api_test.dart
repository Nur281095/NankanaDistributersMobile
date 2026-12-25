import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';
import 'package:nankana_distributers_mobile/core/auth/token_storage.dart';
import 'package:nankana_distributers_mobile/core/config/app_config.dart';
import 'package:nankana_distributers_mobile/core/network/api_client.dart';
import 'package:nankana_distributers_mobile/core/network/api_endpoints.dart';
import 'package:nankana_distributers_mobile/core/network/auth_interceptor.dart';
import 'package:nankana_distributers_mobile/features/notifications/data/notifications_api.dart';
import 'package:nankana_distributers_mobile/features/notifications/models/notification_models.dart';

void main() {
  late Dio dio;
  late DioAdapter adapter;
  late NotificationsApi api;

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
    api = NotificationsApi(ApiClient(dio: dio, config: config));
  });

  test('list maps notifications and order deep-link', () async {
    adapter.onGet(
      ApiEndpoints.notifications,
      (server) => server.reply(200, {
        'success': true,
        'data': [
          {
            'id': 7,
            'title': 'Payment received',
            'message': 'JazzCash payment confirmed.',
            'type': 'payment',
            'data': {'order_id': 15, 'order_number': 'ND-1001'},
            'reference_type': 'order',
            'reference_id': 15,
            'is_read': false,
            'read_at': null,
            'created_at': '2026-08-06T10:00:00+00:00',
          },
          {
            'id': 8,
            'title': 'Weekend offer',
            'message': 'Up to 15% off.',
            'type': 'offer',
            'data': null,
            'reference_type': null,
            'reference_id': null,
            'is_read': true,
            'created_at': '2026-08-05T10:00:00+00:00',
          },
        ],
        'meta': {
          'current_page': 1,
          'last_page': 1,
          'per_page': 20,
          'total': 2,
        },
      }),
      queryParameters: {
        'page': 1,
        'per_page': 20,
      },
    );

    final page = await api.list();

    expect(page.items, hasLength(2));
    final payment = page.items.first;
    expect(payment.id, '7');
    expect(payment.type, NotificationType.payment);
    expect(payment.body, 'JazzCash payment confirmed.');
    expect(payment.unread, isTrue);
    expect(payment.orderId, '15');
    expect(payment.opensOrder, isTrue);
    expect(page.items[1].orderId, isNull);
    expect(page.items[1].unread, isFalse);
  });

  test('unreadCount maps unread_count', () async {
    adapter.onGet(
      ApiEndpoints.notificationsUnreadCount,
      (server) => server.reply(200, {
        'success': true,
        'data': {'unread_count': 3},
      }),
    );

    expect(await api.unreadCount(), 3);
  });

  test('markRead maps updated notification', () async {
    adapter.onPatch(
      ApiEndpoints.notificationRead(7),
      (server) => server.reply(200, {
        'success': true,
        'message': 'Notification marked as read.',
        'data': {
          'id': 7,
          'title': 'Payment received',
          'message': 'JazzCash payment confirmed.',
          'type': 'payment',
          'reference_type': 'order',
          'reference_id': 15,
          'is_read': true,
          'read_at': '2026-08-06T11:00:00+00:00',
          'created_at': '2026-08-06T10:00:00+00:00',
        },
      }),
    );

    final updated = await api.markRead(7);
    expect(updated.unread, isFalse);
    expect(updated.orderId, '15');
  });

  test('markAllRead maps updated_count', () async {
    adapter.onPost(
      ApiEndpoints.notificationsReadAll,
      (server) => server.reply(200, {
        'success': true,
        'data': {'updated_count': 4},
      }),
    );

    expect(await api.markAllRead(), 4);
  });

  test('formatRelativeTime covers common buckets', () {
    final now = DateTime(2026, 8, 6, 12, 0);
    expect(
      formatRelativeTime(now.subtract(const Duration(seconds: 20)), now: now),
      'Just now',
    );
    expect(
      formatRelativeTime(now.subtract(const Duration(minutes: 10)), now: now),
      '10 min ago',
    );
    expect(
      formatRelativeTime(now.subtract(const Duration(hours: 2)), now: now),
      '2 hours ago',
    );
    expect(
      formatRelativeTime(now.subtract(const Duration(days: 1)), now: now),
      'Yesterday',
    );
  });

  test('mapNotification falls back to data.order_id', () {
    final n = mapNotification({
      'id': 9,
      'title': 'Order update',
      'message': 'Packed',
      'type': 'order',
      'data': {'order_id': 42},
      'reference_type': null,
      'reference_id': null,
      'is_read': false,
      'created_at': '2026-08-06T10:00:00+00:00',
    });
    expect(n.orderId, '42');
    expect(n.type, NotificationType.order);
  });
}
