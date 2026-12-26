import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nankana_distributers_mobile/app/app_routes.dart';
import 'package:nankana_distributers_mobile/core/auth/session_controller.dart';
import 'package:nankana_distributers_mobile/core/auth/token_storage.dart';
import 'package:nankana_distributers_mobile/core/models/app_settings.dart';
import 'package:nankana_distributers_mobile/core/models/user.dart';
import 'package:nankana_distributers_mobile/core/network/api_exception.dart';
import 'package:nankana_distributers_mobile/core/network/network_providers.dart';
import 'package:nankana_distributers_mobile/core/services/settings_api.dart';
import 'package:nankana_distributers_mobile/core/settings/app_settings_controller.dart';
import 'package:nankana_distributers_mobile/features/account/account_hub_screen.dart';
import 'package:nankana_distributers_mobile/features/account/data/address_api.dart';
import 'package:nankana_distributers_mobile/features/account/data/address_providers.dart';
import 'package:nankana_distributers_mobile/features/account/models/account_models.dart';
import 'package:nankana_distributers_mobile/features/auth/data/auth_controller.dart';
import 'package:nankana_distributers_mobile/features/checkout/checkout_flow_screen.dart';
import 'package:nankana_distributers_mobile/features/checkout/data/checkout_api.dart';
import 'package:nankana_distributers_mobile/features/checkout/data/checkout_providers.dart';
import 'package:nankana_distributers_mobile/features/checkout/models/checkout_models.dart';
import 'package:nankana_distributers_mobile/features/loyalty/providers.dart';
import 'package:nankana_distributers_mobile/features/phone_verification/data/phone_verification_api.dart';
import 'package:nankana_distributers_mobile/features/phone_verification/phone_verification_controller.dart';
import 'package:nankana_distributers_mobile/features/phone_verification/phone_verification_screen.dart';

const _user = User(
  id: 1,
  name: 'Ali',
  phone: '03001234567',
  status: 'active',
  phoneVerified: false,
);

AppSettings _settings({required bool required}) =>
    AppSettings.fromJson({'phone_verification_required': required});

void main() {
  test('model defaults', () {
    final json = {'id': 1, 'name': 'Ali', 'phone': '03001234567'};

    expect(User.fromJson(json).phoneVerified, isTrue);
    final unverified = User.fromJson({...json, 'phone_verified': false});
    expect(unverified.phoneVerified, isFalse);
    expect(User.fromJson(unverified.toJson()).phoneVerified, isFalse);

    expect(AppSettings.fromJson({}).phoneVerificationRequired, isFalse);
    final required = _settings(required: true);
    expect(required.phoneVerificationRequired, isTrue);
    expect(
      AppSettings.fromJson(required.toJson()).phoneVerificationRequired,
      isTrue,
    );
  });

  testWidgets('waits, then verifies on resume and refreshes the user', (
    tester,
  ) async {
    final api = _FakeApi();
    final auth = _FakeAuth();
    await _pumpScreen(tester, api, auth: auth);

    expect(find.text('03001234567'), findsOneWidget);
    expect(find.text('I have sent it'), findsNothing);
    await tester.tap(find.text('Verify on WhatsApp'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Waiting for your'), findsOneWidget);

    api.next = const PhoneVerificationStatus(verified: true);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();

    expect(find.text('Your phone number is verified.'), findsOneWidget);
    expect(auth.refreshes, 1);
  });

  for (final (reason, text) in [
    ('expired', 'That code has expired'),
    ('sender_mismatch', 'The message came from a different number'),
    ('sender_missing', 'Contact support'),
  ]) {
    testWidgets('shows the $reason state', (tester) async {
      final api = _FakeApi()
        ..next = PhoneVerificationStatus(
          verified: false,
          failureReason: reason,
        );
      await _pumpScreen(tester, api);

      await tester.tap(find.text('Verify on WhatsApp'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('I have sent it'));
      await tester.pumpAndSettle();

      expect(find.textContaining(text), findsOneWidget);
    });
  }

  testWidgets('says when WhatsApp could not open', (tester) async {
    await _pumpScreen(tester, _FakeApi(), opens: false);

    await tester.tap(find.text('Verify on WhatsApp'));
    await tester.pumpAndSettle();

    expect(find.textContaining('WhatsApp could not open'), findsOneWidget);
  });

  testWidgets('shows an API error', (tester) async {
    await _pumpScreen(tester, _FakeApi()..error = const NetworkException());

    await tester.tap(find.text('Verify on WhatsApp'));
    await tester.pumpAndSettle();

    expect(find.textContaining('No internet connection'), findsOneWidget);
    expect(find.text('I have sent it'), findsNothing);
  });

  for (final required in [true, false]) {
    testWidgets('account hub tile when required is $required', (tester) async {
      final container = await _container([
        appSettingsProvider.overrideWithValue(_settings(required: required)),
        loyaltyProvider.overrideWithValue(const AsyncLoading()),
      ]);
      await _pump(
        tester,
        container,
        const Scaffold(body: AccountHubScreen(showNotificationDot: false)),
      );

      expect(
        find.text('Verify phone'),
        required ? findsOneWidget : findsNothing,
      );
    });

    testWidgets('checkout dialog when required is $required', (tester) async {
      final container = await _container([
        settingsApiProvider.overrideWithValue(
          _FakeSettingsApi(_settings(required: required)),
        ),
        addressApiProvider.overrideWithValue(_FakeAddressApi()),
        checkoutApiProvider.overrideWithValue(_FakeCheckoutApi()),
      ]);
      await _pump(tester, container, const CheckoutFlowScreen());
      for (final label in [
        'Continue to Payment',
        'Review Order',
        'Place Order',
      ]) {
        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
      }

      if (required) {
        expect(find.text('Verify your phone'), findsOneWidget);
        await tester.tap(find.widgetWithText(TextButton, 'Verify phone'));
        await tester.pumpAndSettle();
        expect(find.text('phone screen'), findsOneWidget);
      } else {
        expect(find.text('Verify your phone'), findsNothing);
      }
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
    });
  }
}

Future<ProviderContainer> _container(List<Override> overrides) async {
  final container = ProviderContainer(
    overrides: [
      tokenStorageProvider.overrideWithValue(MemoryTokenStorage()),
      ...overrides,
    ],
  );
  addTearDown(container.dispose);
  await container
      .read(sessionControllerProvider.notifier)
      .setAuthenticated('token', user: _user);
  return container;
}

Future<void> _pump(
  WidgetTester tester,
  ProviderContainer container,
  Widget home,
) async {
  await tester.binding.setSurfaceSize(const Size(400, 2400));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        home: home,
        routes: {
          AppRoutes.phoneVerification: (_) => const Text('phone screen'),
        },
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _pumpScreen(
  WidgetTester tester,
  _FakeApi api, {
  _FakeAuth? auth,
  bool opens = true,
}) async {
  final container = await _container([
    phoneVerificationApiProvider.overrideWithValue(api),
    authControllerProvider.overrideWithValue(auth ?? _FakeAuth()),
    whatsAppLauncherProvider.overrideWithValue((_) async => opens),
  ]);
  await _pump(tester, container, const PhoneVerificationScreen());
}

class _FakeApi extends Fake implements PhoneVerificationApi {
  PhoneVerificationStatus next = const PhoneVerificationStatus(verified: false);
  ApiException? error;

  @override
  Future<PhoneVerificationCode> requestCode() async {
    if (error != null) throw error!;
    return const PhoneVerificationCode(waUrl: 'https://wa.me/1?text=code');
  }

  @override
  Future<PhoneVerificationStatus> status() async => next;
}

class _FakeAuth extends Fake implements AuthController {
  int refreshes = 0;

  @override
  Future<User> refreshProfile() async {
    refreshes++;
    return _user;
  }
}

class _FakeSettingsApi extends Fake implements SettingsApi {
  _FakeSettingsApi(this.settings);

  final AppSettings settings;

  @override
  Future<AppSettings> fetch() async => settings;
}

class _FakeAddressApi extends Fake implements AddressApi {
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
}

class _FakeCheckoutApi extends Fake implements CheckoutApi {
  @override
  Future<CheckoutSummary> fetchSummary(CheckoutRequest request) async =>
      CheckoutSummary.fromJson({
        'subtotal': '3000.00',
        'grand_total': '3000.00',
        'min_order_amount': '500.00',
      });

  @override
  Future<PlacedOrder> placeOrder(CheckoutRequest request) async {
    throw const ServerException(
      'Verify your phone first.',
      code: 'phone_verification_required',
    );
  }
}
