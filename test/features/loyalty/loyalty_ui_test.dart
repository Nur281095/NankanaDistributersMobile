import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nankana_distributers_mobile/app/app_routes.dart';
import 'package:nankana_distributers_mobile/core/auth/session_controller.dart';
import 'package:nankana_distributers_mobile/core/auth/token_storage.dart';
import 'package:nankana_distributers_mobile/core/models/user.dart';
import 'package:nankana_distributers_mobile/core/network/api_exception.dart';
import 'package:nankana_distributers_mobile/core/network/api_response.dart';
import 'package:nankana_distributers_mobile/features/account/account_hub_screen.dart';
import 'package:nankana_distributers_mobile/features/loyalty/loyalty_api.dart';
import 'package:nankana_distributers_mobile/features/loyalty/loyalty_balance_card.dart';
import 'package:nankana_distributers_mobile/features/loyalty/models.dart';
import 'package:nankana_distributers_mobile/features/loyalty/providers.dart';
import 'package:nankana_distributers_mobile/features/loyalty/rewards_screen.dart';

const _unverified = LoyaltySummary(
  enabled: true,
  eligible: false,
  reason: 'shop_not_verified',
  balance: 40,
);

const _active = LoyaltySummary(
  enabled: true,
  eligible: true,
  balance: 120,
  nextGift: LoyaltyGift(name: 'Fan', points: 500),
);

Future<ProviderContainer> _pump(
  WidgetTester tester,
  _FakeApi api, {
  Widget child = const LoyaltyBalanceCard(),
  String? accountType = 'shop',
}) async {
  final container = ProviderContainer(
    overrides: [
      tokenStorageProvider.overrideWithValue(MemoryTokenStorage()),
      loyaltyApiProvider.overrideWithValue(api),
    ],
  );
  addTearDown(container.dispose);
  if (accountType != null) {
    await container
        .read(sessionControllerProvider.notifier)
        .setAuthenticated(
          'token',
          user: User(
            id: 1,
            name: 'Ali',
            phone: '03001234567',
            status: 'active',
            accountType: accountType,
          ),
        );
  }
  await tester.binding.setSurfaceSize(const Size(400, 1200));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        home: Scaffold(body: child),
        routes: {
          AppRoutes.shopVerification: (_) =>
              const Text('shop verification route'),
        },
      ),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

void main() {
  testWidgets('shows the balance, then clears it on logout', (tester) async {
    final container = await _pump(tester, _FakeApi(_active));
    expect(find.text('120 points'), findsOneWidget);

    await container
        .read(sessionControllerProvider.notifier)
        .clear(expired: false);
    await tester.pumpAndSettle();

    expect(find.byType(ListTile), findsNothing);
  });

  for (final accountType in ['customer', null]) {
    testWidgets('$accountType sees nothing and nothing is fetched', (
      tester,
    ) async {
      final api = _FakeApi(_active);
      await _pump(tester, api, accountType: accountType);

      expect(find.byType(ListTile), findsNothing);
      expect(api.summaryCalls, 0);
    });
  }

  testWidgets('an unverified shop is asked to verify', (tester) async {
    await _pump(
      tester,
      _FakeApi(
        const LoyaltySummary(
          enabled: true,
          eligible: false,
          reason: 'shop_not_verified',
          balance: 0,
        ),
      ),
    );

    expect(find.text('Verify your shop to earn points'), findsOneWidget);
  });

  testWidgets('an unverified shop with points sees them and can verify', (
    tester,
  ) async {
    await _pump(tester, _FakeApi(_unverified));

    expect(find.text('40 points'), findsOneWidget);
    await tester.tap(find.text('Verify your shop to use them'));
    await tester.pumpAndSettle();

    expect(find.text('shop verification route'), findsOneWidget);
  });

  for (final summary in [_active, _unverified]) {
    testWidgets('account hub shows Rewards, eligible: ${summary.eligible}', (
      tester,
    ) async {
      await _pump(
        tester,
        _FakeApi(summary),
        child: const AccountHubScreen(showNotificationDot: false),
      );

      expect(find.text('Rewards'), findsOneWidget);
    });
  }

  testWidgets('hidden when disabled, missing or failing', (tester) async {
    for (final api in [
      _FakeApi(
        const LoyaltySummary(enabled: false, eligible: true, balance: 50),
      ),
      _FakeApi(null),
      _FakeApi(_active)..summaryError = const NetworkException(),
    ]) {
      await tester.pumpWidget(const SizedBox());
      await _pump(tester, api);
      expect(find.byType(ListTile), findsNothing);
    }
  });

  testWidgets('rewards screen shows progress, gifts and more history', (
    tester,
  ) async {
    await _pump(tester, _FakeApi(_active), child: const RewardsScreen());

    expect(find.text('Redeem at checkout under Use points.'), findsOneWidget);
    expect(find.text('380 more points for Fan'), findsOneWidget);
    expect(find.text('Mug'), findsOneWidget);
    expect(find.text('+20'), findsOneWidget);

    await tester.tap(find.text('Load more'));
    await tester.pumpAndSettle();

    expect(find.text('-10'), findsOneWidget);
    expect(find.text('Load more'), findsNothing);
  });

  testWidgets('rewards screen for an unverified shop has no gifts', (
    tester,
  ) async {
    await _pump(tester, _FakeApi(_unverified), child: const RewardsScreen());

    expect(find.text('40 points'), findsOneWidget);
    expect(find.text('+20'), findsOneWidget);
    expect(find.text('Gifts'), findsNothing);
    expect(find.text('Mug'), findsNothing);
    expect(find.text('Redeem at checkout under Use points.'), findsNothing);

    await tester.tap(find.text('Verify your shop'));
    await tester.pumpAndSettle();

    expect(find.text('shop verification route'), findsOneWidget);
  });

  testWidgets('rewards screen retries after an error', (tester) async {
    final api = _FakeApi(_active)..summaryError = const NetworkException();
    await _pump(tester, api, child: const RewardsScreen());

    api.summaryError = null;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();

    expect(find.text('120 points'), findsOneWidget);
  });
}

class _FakeApi extends Fake implements LoyaltyApi {
  _FakeApi(this.current);

  final LoyaltySummary? current;
  ApiException? summaryError;
  int summaryCalls = 0;

  @override
  Future<LoyaltySummary?> summary() async {
    summaryCalls++;
    if (summaryError case final error?) throw error;
    return current;
  }

  @override
  Future<List<LoyaltyReward>> rewards() async => const [
    LoyaltyReward(id: 1, name: 'Mug', points: 100),
  ];

  @override
  Future<PaginatedData<LoyaltyEntry>> history({
    int page = 1,
    int perPage = 20,
  }) async => PaginatedData(
    items: [LoyaltyEntry(type: 'earn', points: page == 1 ? 20 : -10)],
    meta: PaginationMeta(
      currentPage: page,
      lastPage: 2,
      perPage: perPage,
      total: 2,
    ),
  );
}
