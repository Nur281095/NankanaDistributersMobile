import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nankana_distributers_mobile/app/app_routes.dart';
import 'package:nankana_distributers_mobile/core/auth/session_controller.dart';
import 'package:nankana_distributers_mobile/core/auth/token_storage.dart';
import 'package:nankana_distributers_mobile/core/models/user.dart';
import 'package:nankana_distributers_mobile/core/utils/phone_validation.dart';
import 'package:nankana_distributers_mobile/core/widgets/buttons/app_button.dart';
import 'package:nankana_distributers_mobile/features/account/account_hub_screen.dart';
import 'package:nankana_distributers_mobile/features/account/change_password_screen.dart';
import 'package:nankana_distributers_mobile/features/auth/data/auth_controller.dart';
import 'package:nankana_distributers_mobile/features/auth/login_screen.dart';
import 'package:nankana_distributers_mobile/features/loyalty/loyalty_api.dart';
import 'package:nankana_distributers_mobile/features/loyalty/models.dart';
import 'package:nankana_distributers_mobile/features/loyalty/providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('normalizePhone accepts country code, spaces and dashes', () {
    for (final input in [
      '03001234567',
      '+923001234567',
      '923001234567',
      '00923001234567',
      '+92 300 123-4567',
      ' 0300-1234567 ',
    ]) {
      expect(normalizePhone(input), '03001234567', reason: input);
    }
    expect(isValidPakistanPhone(normalizePhone('+92400123456')), isFalse);
    expect(isValidPakistanPhone(normalizePhone('3001234567')), isFalse);
  });

  test('must_change_password defaults to false', () {
    expect(User.fromJson({'id': 1}).mustChangePassword, isFalse);
    final user = User.fromJson({'id': 1, 'must_change_password': true});
    expect(user.mustChangePassword, isTrue);
    expect(User.fromJson(user.toJson()).mustChangePassword, isTrue);
  });

  testWidgets('login sends a normalized phone and forces a new password', (
    tester,
  ) async {
    final auth = _FakeAuth();
    RouteSettings? pushed;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [authControllerProvider.overrideWithValue(auth)],
        child: MaterialApp(
          home: const LoginScreen(),
          onGenerateRoute: (settings) {
            pushed = settings;
            return MaterialPageRoute<void>(builder: (_) => const SizedBox());
          },
        ),
      ),
    );

    await tester.enterText(find.byType(TextField).first, '+92 300-1234567');
    await tester.enterText(find.byType(TextField).last, 'temp1234');
    final signIn = find.widgetWithText(AppButton, 'Sign in');
    await tester.ensureVisible(signIn);
    await tester.tap(signIn);
    await tester.pumpAndSettle();

    expect(auth.phone, '03001234567');
    expect(pushed?.name, AppRoutes.changePassword);
    expect(pushed?.arguments, {'forced': true});
  });

  testWidgets('forced password change offers logout but no back', (
    tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: ChangePasswordScreen(forced: true)),
      ),
    );

    expect(find.text('Logout'), findsOneWidget);
    expect(find.byIcon(Icons.arrow_back_rounded), findsNothing);
    expect(
      tester.widget<PopScope>(find.byType(PopScope)).canPop,
      isFalse,
    );
  });

  for (final (type, shown, hidden) in [
    ('customer', 'Apply as a shop', 'Shop Verification · Unverified'),
    ('shop', 'Shop Verification · Unverified', 'Apply as a shop'),
  ]) {
    testWidgets('account hub for a $type shows "$shown"', (tester) async {
      final container = ProviderContainer(
        overrides: [
          tokenStorageProvider.overrideWithValue(MemoryTokenStorage()),
          loyaltyApiProvider.overrideWithValue(_NoLoyalty()),
        ],
      );
      addTearDown(container.dispose);
      await container
          .read(sessionControllerProvider.notifier)
          .setAuthenticated(
            'token',
            user: User(
              id: 1,
              name: 'Ali',
              phone: '03001234567',
              status: 'active',
              accountType: type,
            ),
          );

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: Scaffold(body: AccountHubScreen())),
        ),
      );

      expect(find.text(shown), findsOneWidget);
      expect(find.text(hidden), findsNothing);
    });
  }
}

class _NoLoyalty extends Fake implements LoyaltyApi {
  @override
  Future<LoyaltySummary?> summary() async => null;
}

class _FakeAuth extends Fake implements AuthController {
  String? phone;

  @override
  Future<User> login({required String phone, required String password}) async {
    this.phone = phone;
    return const User(
      id: 1,
      name: 'Ali',
      phone: '03001234567',
      status: 'active',
      mustChangePassword: true,
    );
  }
}
