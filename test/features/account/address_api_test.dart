import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';
import 'package:nankana_distributers_mobile/core/auth/token_storage.dart';
import 'package:nankana_distributers_mobile/core/config/app_config.dart';
import 'package:nankana_distributers_mobile/core/network/api_client.dart';
import 'package:nankana_distributers_mobile/core/network/api_endpoints.dart';
import 'package:nankana_distributers_mobile/core/network/auth_interceptor.dart';
import 'package:nankana_distributers_mobile/features/account/data/address_api.dart';

void main() {
  late Dio dio;
  late DioAdapter adapter;
  late AddressApi api;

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
    api = AddressApi(ApiClient(dio: dio, config: config));
  });

  test('list maps address fields and default flag', () async {
    adapter.onGet(
      ApiEndpoints.addresses,
      (server) => server.reply(200, {
        'success': true,
        'data': [
          {
            'id': 3,
            'label': 'Main Shop',
            'name': 'Ali Khan',
            'phone': '03001234567',
            'address': 'Shop 12, Anarkali',
            'city': 'Lahore',
            'area': 'Anarkali',
            'is_default': true,
          },
        ],
      }),
    );

    final addresses = await api.list();
    expect(addresses, hasLength(1));
    expect(addresses.single.id, '3');
    expect(addresses.single.label, 'Main Shop');
    expect(addresses.single.contactName, 'Ali Khan');
    expect(addresses.single.isDefault, isTrue);
    expect(addresses.single.addressBlock, contains('Anarkali'));
  });

  test('create posts payload and returns mapped address', () async {
    adapter.onPost(
      ApiEndpoints.addresses,
      (server) => server.reply(201, {
        'success': true,
        'message': 'Address saved successfully.',
        'data': {
          'id': 8,
          'label': 'Warehouse',
          'name': 'Sara',
          'phone': '03007654321',
          'address': 'Plot 4',
          'city': 'Lahore',
          'area': 'Multan Road',
          'is_default': false,
        },
      }),
      data: {
        'label': 'Warehouse',
        'name': 'Sara',
        'phone': '03007654321',
        'address': 'Plot 4',
        'city': 'Lahore',
        'area': 'Multan Road',
        'is_default': false,
      },
    );

    final created = await api.create(
      label: 'Warehouse',
      name: 'Sara',
      phone: '03007654321',
      address: 'Plot 4',
      city: 'Lahore',
      area: 'Multan Road',
    );
    expect(created.id, '8');
    expect(created.street, 'Plot 4');
  });
}
