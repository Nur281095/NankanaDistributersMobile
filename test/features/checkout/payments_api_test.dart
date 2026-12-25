import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';
import 'package:nankana_distributers_mobile/core/auth/token_storage.dart';
import 'package:nankana_distributers_mobile/core/config/app_config.dart';
import 'package:nankana_distributers_mobile/core/network/api_client.dart';
import 'package:nankana_distributers_mobile/core/network/api_endpoints.dart';
import 'package:nankana_distributers_mobile/core/network/auth_interceptor.dart';
import 'package:nankana_distributers_mobile/features/checkout/data/payments_api.dart';
import 'package:nankana_distributers_mobile/features/checkout/models/checkout_models.dart';

void main() {
  late Dio dio;
  late DioAdapter adapter;
  late PaymentsApi api;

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
    api = PaymentsApi(ApiClient(dio: dio, config: config));
  });

  test('initiate maps JazzCash redirect payload', () async {
    adapter.onPost(
      ApiEndpoints.paymentsInitiate,
      (server) => server.reply(200, {
        'success': true,
        'data': {
          'gateway': 'jazzcash',
          'method': 'GET',
          'action_url': 'https://sandbox.jazzcash.com.pk/form',
          'redirect_url':
              'https://nankanadistributors.com/payments/jazzcash/checkout/abc',
          'reference': 'JC-99',
          'payment_id': 12,
          'fields': {
            'pp_TxnRefNo': 'JC-99',
            'pp_Amount': '94900',
            'pp_SecureHash': 'HASH',
          },
        },
      }),
      data: {
        'order_id': 99,
        'payment_method': 'jazzcash',
      },
    );

    final result = await api.initiate(
      orderId: 99,
      paymentMethod: PaymentMethod.jazzcash,
    );

    expect(result.gateway, 'jazzcash');
    expect(result.method, 'GET');
    expect(result.usesGetRedirect, isTrue);
    expect(result.redirectUrl, contains('/payments/jazzcash/checkout/'));
    expect(result.paymentId, 12);
    expect(result.fields['pp_TxnRefNo'], 'JC-99');
    expect(result.fields.containsKey('pp_Password'), isFalse);
  });

  test('initiate maps Easypaisa POST fields', () async {
    adapter.onPost(
      ApiEndpoints.paymentsInitiate,
      (server) => server.reply(200, {
        'success': true,
        'data': {
          'gateway': 'easypaisa',
          'method': 'POST',
          'action_url': 'https://easypaystg.easypaisa.com.pk/easypay/Index.jsf',
          'confirm_url':
              'https://easypaystg.easypaisa.com.pk/easypay/Confirm.jsf',
          'reference': 'EP-42',
          'payment_id': 7,
          'fields': {
            'storeId': '123',
            'amount': '949.00',
            'orderRefNum': 'EP-42',
            'merchantHashedReq': 'xyz',
          },
        },
      }),
      data: {
        'order_id': 42,
        'payment_method': 'easypaisa',
      },
    );

    final result = await api.initiate(
      orderId: 42,
      paymentMethod: PaymentMethod.easypaisa,
    );

    expect(result.gateway, 'easypaisa');
    expect(result.usesGetRedirect, isFalse);
    expect(result.actionUrl, contains('easypaisa'));
    expect(result.fields['orderRefNum'], 'EP-42');
    expect(result.confirmUrl, isNotNull);
  });
}
