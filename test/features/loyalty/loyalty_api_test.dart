import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nankana_distributers_mobile/core/config/app_config.dart';
import 'package:nankana_distributers_mobile/core/network/api_client.dart';
import 'package:nankana_distributers_mobile/core/network/api_exception.dart';
import 'package:nankana_distributers_mobile/features/loyalty/loyalty_api.dart';

const _config = AppConfig(
  apiBaseUrl: 'https://example.test/api/v1',
  appUrl: 'https://example.test',
);

LoyaltyApi _api(int status, Object? body) {
  final dio = Dio(BaseOptions(baseUrl: _config.apiBaseUrl));
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) {
        final response = Response<Object?>(
          requestOptions: options,
          statusCode: status,
          data: body,
        );
        if (status == 200) return handler.resolve(response);
        handler.reject(
          DioException.badResponse(
            statusCode: status,
            requestOptions: options,
            response: response,
          ),
        );
      },
    ),
  );
  return LoyaltyApi(ApiClient(dio: dio, config: _config), _config);
}

void main() {
  test('parses the summary', () async {
    final summary = await _api(200, {
      'success': true,
      'data': {
        'enabled': true,
        'eligible': true,
        'reason': null,
        'balance': -5,
        'min_redeem': 100,
        'rupees_per_point': 100,
        'redeem_value': 1,
        'next_gift': {'name': 'Fan', 'points': 500},
      },
    }).summary();

    expect(summary!.isActive, isTrue);
    expect(summary.balance, -5);
    expect(summary.nextGift!.points, 500);
  });

  test('a server without loyalty endpoints gives null', () async {
    expect(await _api(404, {'message': 'Not found'}).summary(), isNull);
  });

  test('other failures are not hidden', () {
    expect(
      _api(500, {'message': 'Boom'}).summary(),
      throwsA(isA<ServerException>()),
    );
  });

  test('parses history with paging and rewards with image URLs', () async {
    final history = await _api(200, {
      'success': true,
      'data': [
        {
          'type': 'earn',
          'points': 20,
          'note': null,
          'order_number': 'ORD-1001',
          'created_at': '2026-12-26T10:00:00+00:00',
        },
      ],
      'meta': {'current_page': 1, 'last_page': 2, 'per_page': 20, 'total': 21},
    }).history();
    final rewards = await _api(200, {
      'success': true,
      'data': [
        {'id': 1, 'name': 'Mug', 'image_url': 'loyalty/mug.jpg', 'points': 100},
      ],
    }).rewards();

    expect(history.hasMorePages, isTrue);
    expect(history.items.single.label, 'Points earned');
    expect(
      rewards.single.imageUrl,
      'https://example.test/storage/loyalty/mug.jpg',
    );
  });
}
