import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nankana_distributers_mobile/core/config/app_config.dart';
import 'package:nankana_distributers_mobile/core/network/api_client.dart';
import 'package:nankana_distributers_mobile/core/network/network_providers.dart';
import 'package:nankana_distributers_mobile/core/widgets/buttons/app_button.dart';
import 'package:nankana_distributers_mobile/features/auth/login_screen.dart';
import 'package:nankana_distributers_mobile/features/auth/register_screen.dart';
import 'package:nankana_distributers_mobile/features/auth/widgets/auth_text_field.dart';

void main() {
  for (final signup in [false, true]) {
    testWidgets(
      '${signup ? 'Signup' : 'Login'} rejects invalid phone before auth request',
      (tester) async {
        var authRequests = 0;
        final dio = Dio();
        dio.interceptors.add(
          InterceptorsWrapper(
            onRequest: (options, handler) {
              if (options.path.contains('login') ||
                  options.path.contains('register')) {
                authRequests++;
              }
              handler.reject(DioException(requestOptions: options));
            },
          ),
        );
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              apiClientProvider.overrideWithValue(
                ApiClient(dio: dio, config: AppConfig.production),
              ),
            ],
            child: MaterialApp(
              home: signup ? const RegisterScreen() : const LoginScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final phone = find.descendant(
          of: find.byWidgetPredicate(
            (widget) =>
                widget is AuthTextField && widget.label == 'Phone Number',
          ),
          matching: find.byType(TextField),
        );
        await tester.enterText(phone, '04001234567');
        tester.testTextInput.hide();
        await tester.pumpAndSettle();
        final submit = find.widgetWithText(
          AppButton,
          signup ? 'Create account' : 'Sign in',
        );
        await tester.ensureVisible(submit);
        await tester.pumpAndSettle();
        await tester.tap(submit);
        await tester.pumpAndSettle();
        await tester.ensureVisible(phone);
        await tester.pumpAndSettle();
        expect(
          find.text(
            'Enter an 11-digit Pakistani mobile number, e.g. 03001234567.',
          ),
          findsOneWidget,
        );
        expect(authRequests, 0);
      },
    );
  }
}
