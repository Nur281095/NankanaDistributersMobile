import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nankana_distributers_mobile/core/auth/session_controller.dart';
import 'package:nankana_distributers_mobile/core/auth/token_storage.dart';
import 'package:nankana_distributers_mobile/core/models/app_settings.dart';
import 'package:nankana_distributers_mobile/core/models/user.dart';
import 'package:nankana_distributers_mobile/core/network/api_exception.dart';
import 'package:nankana_distributers_mobile/core/network/network_providers.dart';
import 'package:nankana_distributers_mobile/core/services/settings_api.dart';
import 'package:nankana_distributers_mobile/core/settings/app_settings_controller.dart';
import 'package:nankana_distributers_mobile/features/account/data/address_api.dart';
import 'package:nankana_distributers_mobile/features/account/data/address_providers.dart';
import 'package:nankana_distributers_mobile/features/account/delivery_location_screen.dart';
import 'package:nankana_distributers_mobile/features/account/models/account_models.dart';
import 'package:nankana_distributers_mobile/features/account/outside_route.dart';
import 'package:nankana_distributers_mobile/features/checkout/checkout_flow_screen.dart';
import 'package:nankana_distributers_mobile/features/checkout/data/checkout_api.dart';
import 'package:nankana_distributers_mobile/features/checkout/data/checkout_providers.dart';
import 'package:nankana_distributers_mobile/features/shop_verification/shop_verification_screen.dart';

const _title = 'Outside our delivery route';

Future<void> _openDialog(
  WidgetTester tester,
  _FakeAddressApi api,
  AddressLocation location,
) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () => showOutsideRouteDialog(
              context,
              api: api,
              addressId: '3',
              location: location,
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

void main() {
  for (final enforced in [false, true]) {
    testWidgets('saving outside the area, enforcement $enforced', (
      tester,
    ) async {
      // Cached the other way round: the screen must ask the server again.
      final settings = _FakeSettingsApi(!enforced);
      final container = ProviderContainer(
        overrides: [
          settingsApiProvider.overrideWithValue(settings),
          addressApiProvider.overrideWithValue(_FakeAddressApi()),
          shopVerificationDeviceProvider.overrideWithValue(_FakeDevice()),
        ],
      );
      addTearDown(container.dispose);
      await container.read(appSettingsControllerProvider.notifier).load();
      settings.enforced = enforced;
      await tester.binding.setSurfaceSize(const Size(400, 1200));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: DeliveryLocationScreen()),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Use current location'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Confirm and save'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      final shown = enforced ? findsOneWidget : findsNothing;
      expect(find.text(_title), shown);
      expect(find.text('Request this route'), findsNothing);
      // The fake saves a pending pin, shown in the popup and behind it.
      expect(
        find.text('Route request: Pending'),
        enforced ? findsNWidgets(2) : findsNothing,
      );
      expect(
        find.text('Delivery location saved'),
        enforced ? findsNothing : findsOneWidget,
      );
      await tester.pumpAndSettle(const Duration(seconds: 3));
    });
  }

  testWidgets('sends the request with the note only once', (tester) async {
    final api = _FakeAddressApi()..hold = Completer<void>();
    await _openDialog(
      tester,
      api,
      const AddressLocation(areaStatus: 'outside', locationRevision: 4),
    );
    expect(find.text(_title), findsOneWidget);
    expect(find.text('Change location'), findsOneWidget);
    expect(find.text('Close'), findsOneWidget);

    await tester.tap(find.text('Request this route'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Near the mill');
    await tester.tap(find.text('Send request'));
    await tester.tap(find.text('Send request'));
    await tester.pump();
    expect(api.requests, [(4, 'Near the mill')]);

    api.hold!.complete();
    await tester.pumpAndSettle();
    expect(find.text('Route request: Pending'), findsOneWidget);
  });

  for (final (status, label) in [
    ('pending', 'Pending'),
    ('approved', 'Approved'),
    ('rejected', 'Not approved'),
  ]) {
    testWidgets('shows $label with the admin note', (tester) async {
      await _openDialog(
        tester,
        _FakeAddressApi(),
        AddressLocation(areaStatus: status, adminNote: 'Too far'),
      );
      expect(find.text('Route request: $label'), findsOneWidget);
      expect(find.text('Admin note: Too far'), findsOneWidget);
      expect(find.text('Request this route'), findsNothing);
    });
  }

  testWidgets('checkout shows the popup and stays blocked', (tester) async {
    final container = ProviderContainer(
      overrides: [
        tokenStorageProvider.overrideWithValue(MemoryTokenStorage()),
        appSettingsProvider.overrideWithValue(null),
        addressApiProvider.overrideWithValue(_FakeAddressApi()),
        checkoutApiProvider.overrideWithValue(_OutsideCheckoutApi()),
      ],
    );
    addTearDown(container.dispose);
    await container
        .read(sessionControllerProvider.notifier)
        .setAuthenticated(
          'token',
          user: const User(
            id: 1,
            name: 'Ali',
            phone: '03001234567',
            status: 'active',
            accountType: 'shop',
          ),
        );
    await tester.binding.setSurfaceSize(const Size(400, 2400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: CheckoutFlowScreen()),
      ),
    );
    await tester.pumpAndSettle();

    for (var attempt = 0; attempt < 2; attempt++) {
      await tester.tap(find.text('Continue to Payment'));
      await tester.pumpAndSettle();
      expect(find.text(_title), findsOneWidget);
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();
      expect(find.text('Place Order'), findsNothing);
    }
  });
}

class _FakeAddressApi extends Fake implements AddressApi {
  final requests = <(int, String?)>[];
  Completer<void>? hold;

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
  Future<AddressLocation> getLocation(String id) async =>
      const AddressLocation(areaStatus: 'outside', locationRevision: 4);

  @override
  Future<AddressLocation> saveLocation(
    String id, {
    required double latitude,
    required double longitude,
    required double accuracy,
    required DateTime capturedAt,
  }) async => const AddressLocation(areaStatus: 'pending');

  @override
  Future<AddressLocation> requestCoverage(
    String id, {
    required int locationRevision,
    String? note,
  }) async {
    requests.add((locationRevision, note));
    await hold?.future;
    return const AddressLocation(areaStatus: 'pending');
  }
}

class _OutsideCheckoutApi extends Fake implements CheckoutApi {
  @override
  Future<CheckoutSummary> fetchSummary(CheckoutRequest request) async {
    throw const ValidationException(
      'Outside delivery zone.',
      code: 'outside_delivery_zone',
    );
  }
}

class _FakeSettingsApi extends Fake implements SettingsApi {
  _FakeSettingsApi(this.enforced);

  bool enforced;

  @override
  Future<AppSettings> fetch() async =>
      AppSettings.fromJson({'delivery_area_enforced': enforced});
}

class _FakeDevice extends Fake implements ShopVerificationDevice {
  @override
  Future<ShopLocation> currentLocation() async => (
    latitude: 31.45,
    longitude: 73.7,
    accuracy: 10.0,
    capturedAt: DateTime(2026),
    isMocked: false,
  );
}
