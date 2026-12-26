import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';
import 'package:nankana_distributers_mobile/core/auth/token_storage.dart';
import 'package:nankana_distributers_mobile/core/config/app_config.dart';
import 'package:nankana_distributers_mobile/core/models/user.dart';
import 'package:nankana_distributers_mobile/core/network/api_client.dart';
import 'package:nankana_distributers_mobile/core/network/api_endpoints.dart';
import 'package:nankana_distributers_mobile/core/network/api_exception.dart';
import 'package:nankana_distributers_mobile/core/models/app_settings.dart';
import 'package:nankana_distributers_mobile/core/network/auth_interceptor.dart';
import 'package:nankana_distributers_mobile/core/network/network_providers.dart';
import 'package:nankana_distributers_mobile/core/services/settings_api.dart';
import 'package:nankana_distributers_mobile/features/account/data/address_api.dart';
import 'package:nankana_distributers_mobile/features/account/data/address_providers.dart';
import 'package:nankana_distributers_mobile/features/account/delivery_location_screen.dart';
import 'package:nankana_distributers_mobile/features/account/models/account_models.dart';
import 'package:nankana_distributers_mobile/features/auth/data/auth_api.dart';
import 'package:nankana_distributers_mobile/features/checkout/data/checkout_api.dart';
import 'package:nankana_distributers_mobile/features/checkout/models/checkout_models.dart';
import 'package:nankana_distributers_mobile/features/shop_verification/shop_verification_screen.dart';

void main() {
  const config = AppConfig(
    apiBaseUrl: 'https://nankanadistributors.com/api/v1',
    appUrl: 'https://nankanadistributors.com',
  );

  late DioAdapter adapter;
  late ApiClient client;

  setUp(() {
    final dio = ApiClient.createDio(
      config: config,
      authInterceptor: AuthInterceptor(
        tokenStorage: MemoryTokenStorage(),
        onUnauthorized: () async {},
      ),
    );
    adapter = DioAdapter(dio: dio);
    client = ApiClient(dio: dio, config: config);
  });

  test('user account type defaults to shop', () {
    final json = {'id': 1, 'name': 'Ali', 'phone': '03001234567'};

    expect(User.fromJson(json).isCustomer, isFalse);
    final customer = User.fromJson({...json, 'account_type': 'customer'});
    expect(customer.isCustomer, isTrue);
    expect(User.fromJson(customer.toJson()).isCustomer, isTrue);
  });

  test('customer sign-up sends the account type and no shop name', () async {
    adapter.onPost(
      ApiEndpoints.authRegister,
      (server) => server.reply(201, {
        'success': true,
        'data': {
          'token': 't',
          'user': {
            'id': 1,
            'name': 'Ali',
            'phone': '03001234567',
            'account_type': 'customer',
          },
        },
      }),
      data: {
        'name': 'Ali',
        'phone': '03001234567',
        'password': 'password1',
        'password_confirmation': 'password1',
        'account_type': 'customer',
      },
    );

    final result = await AuthApi(client).register(
      name: 'Ali',
      phone: '03001234567',
      password: 'password1',
      passwordConfirmation: 'password1',
      accountType: 'customer',
    );

    expect(result.user.isCustomer, isTrue);
  });

  test('saveLocation puts the pin and returns the area status', () async {
    final capturedAt = DateTime.utc(2026, 1, 2, 3);
    adapter.onPut(
      ApiEndpoints.addressLocation(3),
      (server) => server.reply(200, {
        'success': true,
        'data': {
          'area_status': 'outside',
          'location_revision': 2,
        },
      }),
      data: {
        'latitude': 31.45,
        'longitude': 73.7,
        'gps_accuracy_m': 12.0,
        'captured_at': capturedAt.toIso8601String(),
      },
    );

    final saved = await AddressApi(client).saveLocation(
      '3',
      latitude: 31.45,
      longitude: 73.7,
      accuracy: 12,
      capturedAt: capturedAt,
    );

    expect(saved.areaStatus, 'outside');
    expect(saved.locationRevision, 2);
  });

  for (final (status, code) in [
    (403, 'login_required'),
    (422, 'location_required'),
    (422, 'outside_delivery_zone'),
    (422, 'cod_limit_exceeded'),
  ]) {
    test('placeOrder exposes $code', () async {
      adapter.onPost(
        ApiEndpoints.checkoutPlaceOrder,
        (server) => server.reply(status, {
          'success': false,
          'message': 'Rejected',
          'code': code,
        }),
        data: Matchers.any,
      );

      await expectLater(
        CheckoutApi(client).placeOrder(
          const CheckoutRequest.authenticated(
            paymentMethod: PaymentMethod.cod,
            addressId: '3',
          ),
        ),
        throwsA(isA<ApiException>().having((e) => e.code, 'code', code)),
      );
    });
  }

  testWidgets('confirms an accurate location and saves it', (tester) async {
    final api = _FakeAddressApi();
    await _pump(tester, api, _FakeDevice());

    await tester.tap(find.text('Use current location'));
    await tester.pumpAndSettle();
    expect(find.text('Location found (accurate to 10 m)'), findsOneWidget);
    expect(api.savedId, isNull);

    await tester.tap(find.text('Confirm and save'));
    await tester.pumpAndSettle();
    expect(api.savedId, '3');

    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('rejects a weak location', (tester) async {
    await _pump(tester, _FakeAddressApi(), _FakeDevice(accuracy: 250));

    await tester.tap(find.text('Use current location'));
    await tester.pumpAndSettle();

    expect(find.textContaining('only accurate to 250 m'), findsOneWidget);
    expect(find.text('Update location'), findsNothing);
  });

  testWidgets('rejects a mock location', (tester) async {
    await _pump(tester, _FakeAddressApi(), _FakeDevice(isMocked: true));

    await tester.tap(find.text('Use current location'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Mock location detected'), findsOneWidget);
  });

  testWidgets('offers settings when GPS is off', (tester) async {
    await _pump(tester, _FakeAddressApi(), _FakeDevice(gpsOff: true));

    await tester.tap(find.text('Use current location'));
    await tester.pumpAndSettle();

    expect(find.textContaining('GPS is off'), findsOneWidget);
    expect(find.text('Open settings'), findsOneWidget);
  });
}

Future<void> _pump(
  WidgetTester tester,
  _FakeAddressApi api,
  _FakeDevice device,
) async {
  await tester.binding.setSurfaceSize(const Size(400, 900));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        settingsApiProvider.overrideWithValue(_FakeSettingsApi()),
        addressApiProvider.overrideWithValue(api),
        shopVerificationDeviceProvider.overrideWithValue(device),
      ],
      // Pushed over a home route so that saving has somewhere to pop to.
      child: MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const DeliveryLocationScreen(),
              ),
            ),
            child: const Text('Open'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Open'));
  await tester.pumpAndSettle();
}

class _FakeAddressApi extends Fake implements AddressApi {
  String? savedId;

  @override
  Future<AddressLocation> getLocation(String id) async =>
      const AddressLocation(areaStatus: 'location_missing');

  @override
  Future<List<SavedAddress>> list() async => const [
    SavedAddress(
      id: '3',
      label: 'Home',
      contactName: 'Ali',
      phone: '03001234567',
      addressBlock: 'House 1',
      street: 'House 1',
      city: 'Nankana Sahib',
      area: 'Model Town',
      isDefault: true,
    ),
  ];

  @override
  Future<AddressLocation> saveLocation(
    String id, {
    required double latitude,
    required double longitude,
    required double accuracy,
    required DateTime capturedAt,
  }) async {
    savedId = id;
    return const AddressLocation(areaStatus: 'inside');
  }
}

class _FakeDevice extends Fake implements ShopVerificationDevice {
  _FakeDevice({this.accuracy = 10, this.isMocked = false, this.gpsOff = false});

  final double accuracy;
  final bool isMocked;
  final bool gpsOff;

  @override
  Future<ShopLocation> currentLocation() async {
    if (gpsOff) {
      throw const ShopDeviceException(
        'GPS is off. Turn on location and try again.',
        fix: ShopDeviceFix.locationSettings,
      );
    }
    return (
      latitude: 31.45,
      longitude: 73.7,
      accuracy: accuracy,
      capturedAt: DateTime.utc(2026, 1, 2, 3),
      isMocked: isMocked,
    );
  }
}

class _FakeSettingsApi extends Fake implements SettingsApi {
  @override
  Future<AppSettings> fetch() async => AppSettings.fromJson(const {});
}
