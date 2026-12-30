import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nankana_distributers_mobile/app/app_router.dart';
import 'package:nankana_distributers_mobile/app/app_routes.dart';
import 'package:nankana_distributers_mobile/core/auth/session_controller.dart';
import 'package:nankana_distributers_mobile/core/auth/token_storage.dart';
import 'package:nankana_distributers_mobile/core/models/app_settings.dart';
import 'package:nankana_distributers_mobile/core/models/user.dart';
import 'package:nankana_distributers_mobile/core/settings/app_settings_controller.dart';
import 'package:nankana_distributers_mobile/core/widgets/buttons/app_button.dart';
import 'package:nankana_distributers_mobile/features/account/support_screen.dart';
import 'package:nankana_distributers_mobile/features/auth/data/auth_controller.dart';
import 'package:nankana_distributers_mobile/features/shop_verification/data/shop_verification_api.dart';
import 'package:nankana_distributers_mobile/features/shop_verification/shop_verification_screen.dart';

const _gateTitle = 'Verify your shop to use the app';

User _user(String status, {String accountType = 'shop'}) => User(
  id: 1,
  name: 'Ali',
  phone: '03001234567',
  status: 'active',
  accountType: accountType,
  shopVerificationStatus: status,
);

void main() {
  for (final (name, required, user) in [
    ('the setting is off', false, _user('unverified')),
    ('the shop is verified', true, _user('verified')),
    ('a customer', true, _user('unverified', accountType: 'customer')),
    ('a guest', true, null),
  ]) {
    testWidgets('no gate when $name', (tester) async {
      await _pump(tester, required: required, user: user);

      expect(find.byType(SupportScreen), findsOneWidget);
      expect(find.byType(ShopVerificationScreen), findsNothing);
    });
  }

  testWidgets('an unverified shop sees only shop verification', (tester) async {
    await _pump(tester, user: _user('unverified'));

    expect(find.byType(SupportScreen), findsNothing);
    expect(find.text(_gateTitle), findsOneWidget);
    expect(find.text('Take shop photo'), findsOneWidget);
    expect(find.text('Log out'), findsOneWidget);
    expect(find.text('Delete account'), findsOneWidget);
    expect(find.byType(BackButton), findsNothing);
  });

  for (final status in ['rejected', 'revoked']) {
    testWidgets('$status shows the reason and resubmit', (tester) async {
      await _pump(tester, user: _user(status), reason: 'Photo is blurry');

      expect(find.text('Reason: Photo is blurry'), findsOneWidget);
      expect(find.text('Resubmit'), findsOneWidget);
    });
  }

  testWidgets('pending opens the app after refresh finds approval', (
    tester,
  ) async {
    final (api, _) = await _pump(tester, user: _user('pending'));
    expect(find.text('Under review'), findsOneWidget);

    await tester.tap(find.text('Refresh'));
    await tester.pumpAndSettle();
    expect(find.text('Under review'), findsOneWidget);

    api.current = 'verified';
    await tester.tap(find.text('Refresh'));
    await tester.pumpAndSettle();
    expect(find.byType(SupportScreen), findsOneWidget);
  });

  testWidgets('pending opens the app on resume once approved', (tester) async {
    final (api, _) = await _pump(tester, user: _user('pending'));

    api.current = 'verified';
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();

    expect(find.byType(SupportScreen), findsOneWidget);
  });

  testWidgets('a profile refresh from a push opens the app', (tester) async {
    final (api, auth) = await _pump(tester, user: _user('pending'));

    api.current = 'verified';
    await auth.refreshProfile();
    await tester.pumpAndSettle();

    expect(find.byType(SupportScreen), findsOneWidget);
  });

  testWidgets('log out leaves the gate', (tester) async {
    final (_, auth) = await _pump(tester, user: _user('pending'));

    await tester.tap(find.text('Log out'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(AppButton, 'Log out'));
    await tester.pumpAndSettle();

    expect(auth.logouts, 1);
    expect(find.text('welcome screen'), findsOneWidget);
  });
}

/// Opens a gated route through the real router.
Future<(_FakeApi, _FakeAuth)> _pump(
  WidgetTester tester, {
  required User? user,
  bool required = true,
  String? reason,
}) async {
  final api = _FakeApi(user?.shopVerificationStatus ?? 'unverified', reason);
  late final _FakeAuth auth;
  final container = ProviderContainer(
    overrides: [
      tokenStorageProvider.overrideWithValue(MemoryTokenStorage()),
      appSettingsProvider.overrideWithValue(
        AppSettings.fromJson({'shop_verification_required': required}),
      ),
      shopVerificationApiProvider.overrideWithValue(api),
      shopVerificationDeviceProvider.overrideWithValue(_FakeDevice()),
      authControllerProvider.overrideWith((ref) {
        return auth = _FakeAuth(
          ref.read(sessionControllerProvider.notifier),
          api,
        );
      }),
    ],
  );
  addTearDown(container.dispose);
  if (user != null) {
    await container
        .read(sessionControllerProvider.notifier)
        .setAuthenticated('token', user: user);
  }
  container.read(authControllerProvider);
  await tester.binding.setSurfaceSize(const Size(400, 2400));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        onGenerateRoute: (settings) => settings.name == AppRoutes.welcome
            ? MaterialPageRoute(builder: (_) => const Text('welcome screen'))
            : onGenerateAppRoute(settings),
        onGenerateInitialRoutes: (_) => [
          onGenerateAppRoute(const RouteSettings(name: AppRoutes.support))!,
        ],
      ),
    ),
  );
  await tester.pumpAndSettle();
  return (api, auth);
}

class _FakeApi extends Fake implements ShopVerificationApi {
  _FakeApi(this.current, this.reason);

  String current;
  final String? reason;

  @override
  Future<ShopVerification> status() async =>
      ShopVerification(status: current, reason: reason);
}

class _FakeAuth extends Fake implements AuthController {
  _FakeAuth(this.session, this.api);

  final SessionController session;
  final _FakeApi api;
  int logouts = 0;

  @override
  Future<User> refreshProfile() async {
    final user = _user(api.current);
    session.setUser(user);
    return user;
  }

  @override
  Future<void> logout() async {
    logouts++;
    await session.clear(expired: false);
  }
}

class _FakeDevice extends Fake implements ShopVerificationDevice {
  @override
  Future<ShopPhoto?> retrieveLostPhoto() async => null;
}
