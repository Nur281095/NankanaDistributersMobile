import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nankana_distributers_mobile/core/auth/session_controller.dart';
import 'package:nankana_distributers_mobile/core/auth/token_storage.dart';
import 'package:nankana_distributers_mobile/core/models/user.dart';
import 'package:nankana_distributers_mobile/core/network/api_exception.dart';
import 'package:nankana_distributers_mobile/core/settings/app_settings_controller.dart';
import 'package:nankana_distributers_mobile/features/account/data/address_api.dart';
import 'package:nankana_distributers_mobile/features/account/data/address_providers.dart';
import 'package:nankana_distributers_mobile/features/account/models/account_models.dart';
import 'package:nankana_distributers_mobile/features/checkout/checkout_flow_screen.dart';
import 'package:nankana_distributers_mobile/features/checkout/data/checkout_api.dart';
import 'package:nankana_distributers_mobile/features/checkout/data/checkout_providers.dart';
import 'package:nankana_distributers_mobile/features/checkout/models/checkout_models.dart';
import 'package:nankana_distributers_mobile/features/checkout/widgets/checkout_sticky_cta.dart';
import 'package:nankana_distributers_mobile/features/checkout/widgets/use_points_section.dart';

CheckoutSummary _summary(RedeemChoice redeem, {int balance = 120}) {
  return CheckoutSummary.fromJson({
    'subtotal': '3000.00',
    'discount_amount': redeem.type == RedeemType.discount ? '120.00' : '0.00',
    'grand_total': redeem.type == RedeemType.discount ? '2880.00' : '3000.00',
    'min_order_amount': '500.00',
    'loyalty': {
      'enabled': true,
      'eligible': true,
      'balance': balance,
      'min_redeem': 100,
      'max_discount_points': balance,
      'will_earn': 30,
      'gifts': [
        {'id': 1, 'name': 'Mug', 'points': 100, 'affordable': balance >= 100},
      ],
    },
  });
}

Future<void> _openReview(WidgetTester tester, _FakeCheckoutApi api) async {
  final container = ProviderContainer(
    overrides: [
      tokenStorageProvider.overrideWithValue(MemoryTokenStorage()),
      appSettingsProvider.overrideWithValue(null),
      addressApiProvider.overrideWithValue(_FakeAddressApi()),
      checkoutApiProvider.overrideWithValue(api),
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
  await tester.tap(find.text('Continue to Payment'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Review Order'));
  await tester.pumpAndSettle();
}

VoidCallback? _cta(WidgetTester tester) =>
    tester.widget<CheckoutStickyCta>(find.byType(CheckoutStickyCta)).onPressed;

void main() {
  test('request sends only the fields of the chosen option', () {
    Map<String, dynamic> json(RedeemChoice redeem) =>
        CheckoutRequest.authenticated(
          paymentMethod: PaymentMethod.cod,
          addressId: '3',
          redeem: redeem,
        ).toJson();

    expect(json(const RedeemChoice.none()), {
      'payment_method': 'cod',
      'address_id': 3,
    });
    expect(json(const RedeemChoice.discount(120)), {
      'payment_method': 'cod',
      'address_id': 3,
      'redeem_type': 'discount',
      'redeem_points': 120,
    });
    expect(json(const RedeemChoice.gift(1)), {
      'payment_method': 'cod',
      'address_id': 3,
      'redeem_type': 'gift',
      'reward_id': 1,
    });
  });

  testWidgets('refetches on a choice and blocks Place Order meanwhile', (
    tester,
  ) async {
    final api = _FakeCheckoutApi();
    await _openReview(tester, api);
    expect(find.text('You will earn 30 points'), findsOneWidget);
    expect(find.text('Points discount'), findsNothing);

    api.hold = Completer<void>();
    await tester.tap(find.text('Bill discount'));
    await tester.pump();
    expect(_cta(tester), isNull);
    expect(find.text('Grand Total'), findsNothing);

    api.hold!.complete();
    await tester.pumpAndSettle();
    expect(api.requests.last.redeem.points, 120);
    expect(find.text('Points discount'), findsOneWidget);
    expect(_cta(tester), isNotNull);
  });

  testWidgets('a double tap places one order', (tester) async {
    final api = _FakeCheckoutApi();
    await _openReview(tester, api);

    api.placeHold = Completer<void>();
    final place = _cta(tester)!;
    place();
    place();
    await tester.pump();
    expect(api.placeCalls, 1);
    expect(_cta(tester), isNull);

    api.placeError = const NetworkException();
    api.placeHold!.complete();
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });

  testWidgets('a changed gift refreshes the summary and shows why', (
    tester,
  ) async {
    final api = _FakeCheckoutApi();
    await _openReview(tester, api);
    await tester.tap(find.text('Free gift'));
    await tester.pumpAndSettle();
    expect(api.requests.last.redeem.rewardId, 1);

    api.placeError = const ServerException(
      'This gift is out of stock.',
      code: 'gift_out_of_stock',
    );
    final before = api.requests.length;
    await tester.tap(find.text('Place Order'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('This gift is out of stock.'), findsOneWidget);
    expect(api.requests.length, before + 1);
    expect(api.requests.last.redeem.type, RedeemType.none);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });

  testWidgets('below the minimum both options are disabled with a reason', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: UsePointsSection(
            loyalty: _summary(const RedeemChoice.none(), balance: 40).loyalty!,
            choice: const RedeemChoice.none(),
            onChanged: (_) {},
          ),
        ),
      ),
    );

    for (final label in ['Bill discount', 'Free gift']) {
      final chip = tester.widget<ChoiceChip>(
        find.widgetWithText(ChoiceChip, label),
      );
      expect(chip.onSelected, isNull);
    }
    expect(
      find.text('You need at least 100 points to use points.'),
      findsOneWidget,
    );
  });
}

class _FakeCheckoutApi extends Fake implements CheckoutApi {
  final requests = <CheckoutRequest>[];
  Completer<void>? hold;
  Completer<void>? placeHold;
  ApiException? placeError;
  int placeCalls = 0;

  @override
  Future<CheckoutSummary> fetchSummary(CheckoutRequest request) async {
    requests.add(request);
    await hold?.future;
    return _summary(request.redeem);
  }

  @override
  Future<PlacedOrder> placeOrder(CheckoutRequest request) async {
    placeCalls++;
    await placeHold?.future;
    throw placeError!;
  }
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
