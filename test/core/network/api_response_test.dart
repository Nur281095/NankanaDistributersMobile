import 'package:flutter_test/flutter_test.dart';
import 'package:nankana_distributers_mobile/core/network/api_response.dart';

void main() {
  group('ApiResponse.parse', () {
    test('parses success envelope with object data', () {
      final response = ApiResponse.parseObject(
        {
          'success': true,
          'message': 'OK',
          'data': {'business_name': 'Al Basit Traders'},
        },
        fromJson: (data) => data['business_name'] as String,
      );

      expect(response.success, isTrue);
      expect(response.message, 'OK');
      expect(response.data, 'Al Basit Traders');
      expect(response.isPaginated, isFalse);
    });

    test('parses paginated list envelope', () {
      final response = ApiResponse.parseList(
        {
          'success': true,
          'message': null,
          'data': [
            {'id': 1},
            {'id': 2},
          ],
          'meta': {
            'current_page': 1,
            'last_page': 3,
            'per_page': 15,
            'total': 40,
            'from': 1,
            'to': 15,
          },
          'links': {
            'first': 'https://example.com?page=1',
            'last': 'https://example.com?page=3',
            'prev': null,
            'next': 'https://example.com?page=2',
          },
        },
        fromList: (data) => data.cast<Map<String, dynamic>>(),
      );

      expect(response.data, hasLength(2));
      expect(response.meta, isNotNull);
      expect(response.meta!.currentPage, 1);
      expect(response.meta!.hasMorePages, isTrue);
      expect(response.links!.next, contains('page=2'));
      expect(response.links!.prev, isNull);
    });

    test('throws when object data is wrong type', () {
      expect(
        () => ApiResponse.parseObject(
          {'success': true, 'data': []},
          fromJson: (data) => data,
        ),
        throwsA(isA<FormatException>()),
      );
    });
  });

  group('PaginationMeta', () {
    test('hasMorePages is false on last page', () {
      final meta = PaginationMeta.fromJson({
        'current_page': 3,
        'last_page': 3,
        'per_page': 10,
        'total': 25,
        'from': 21,
        'to': 25,
      });
      expect(meta.hasMorePages, isFalse);
    });
  });
}
