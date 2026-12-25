import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nankana_distributers_mobile/core/models/user.dart';
import 'package:nankana_distributers_mobile/core/network/api_exception.dart';
import 'package:nankana_distributers_mobile/features/auth/data/auth_controller.dart';
import 'package:nankana_distributers_mobile/features/shop_verification/data/shop_verification_api.dart';
import 'package:nankana_distributers_mobile/features/shop_verification/shop_verification_screen.dart';

void main() {
  testWidgets('submits, retries a failed upload and shows pending', (
    tester,
  ) async {
    final api = _FakeApi(const ShopVerification(status: 'unverified'))
      ..failures = 1;
    await _pump(tester, api, _FakeDevice());

    await tester.enterText(find.byType(TextField), 'Ali Traders');
    await tester.tap(find.text('Take shop photo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Use current location'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Submit'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Retry upload'));
    await tester.pumpAndSettle();

    expect(api.submissions, 2);
    expect(find.text('Verification pending'), findsOneWidget);
  });

  testWidgets('shows the rejection reason and offers resubmit', (tester) async {
    final api = _FakeApi(
      const ShopVerification(status: 'rejected', reason: 'Photo is blurry'),
    );
    await _pump(tester, api, _FakeDevice());

    expect(find.text('Verification rejected'), findsOneWidget);
    expect(find.text('Reason: Photo is blurry'), findsOneWidget);
    expect(find.text('Resubmit'), findsOneWidget);
  });

  testWidgets('rejects an imprecise location', (tester) async {
    final api = _FakeApi(const ShopVerification(status: 'unverified'));
    await _pump(tester, api, _FakeDevice(accuracy: 250));

    await tester.tap(find.text('Use current location'));
    await tester.pumpAndSettle();

    expect(find.textContaining('only accurate to 250 m'), findsOneWidget);
    expect(find.text('Update location'), findsNothing);
  });

  testWidgets('rejects a mock location', (tester) async {
    final api = _FakeApi(const ShopVerification(status: 'unverified'));
    await _pump(tester, api, _FakeDevice(isMocked: true));

    await tester.tap(find.text('Use current location'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Mock location detected'), findsOneWidget);
  });
}

Future<void> _pump(
  WidgetTester tester,
  _FakeApi api,
  _FakeDevice device,
) async {
  await tester.binding.setSurfaceSize(const Size(400, 1200));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        shopVerificationApiProvider.overrideWithValue(api),
        shopVerificationDeviceProvider.overrideWithValue(device),
        authControllerProvider.overrideWithValue(_FakeAuth()),
      ],
      child: const MaterialApp(home: ShopVerificationScreen()),
    ),
  );
  await tester.pumpAndSettle();
}

class _FakeApi extends Fake implements ShopVerificationApi {
  _FakeApi(this.current);

  final ShopVerification current;
  int failures = 0;
  int submissions = 0;

  @override
  Future<ShopVerification> status() async => current;

  @override
  Future<void> submit({
    required String shopName,
    required Uint8List photoBytes,
    required String filename,
    required double latitude,
    required double longitude,
    required double gpsAccuracyMeters,
    required DateTime capturedAt,
  }) async {
    submissions++;
    if (failures-- > 0) throw const NetworkException();
  }
}

class _FakeAuth extends Fake implements AuthController {
  @override
  Future<User> refreshProfile() async =>
      const User(id: 1, name: 'Ali', phone: '03001234567', status: 'active');
}

class _FakeDevice extends Fake implements ShopVerificationDevice {
  _FakeDevice({this.accuracy = 12, this.isMocked = false});

  final double accuracy;
  final bool isMocked;

  @override
  Future<ShopPhoto?> takePhoto() async => (
    bytes: base64Decode(
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwAD'
      'hgGAWjR9awAAAABJRU5ErkJggg==',
    ),
    filename: 'shop.jpg',
  );

  @override
  Future<ShopPhoto?> retrieveLostPhoto() async => null;

  @override
  Future<ShopLocation> currentLocation() async => (
    latitude: 31.45,
    longitude: 73.7,
    accuracy: accuracy,
    capturedAt: DateTime(2026),
    isMocked: isMocked,
  );
}
