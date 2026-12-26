import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nankana_distributers_mobile/app/app_routes.dart';
import 'package:nankana_distributers_mobile/core/auth/session_controller.dart';
import 'package:nankana_distributers_mobile/core/auth/token_storage.dart';
import 'package:nankana_distributers_mobile/core/config/app_config.dart';
import 'package:nankana_distributers_mobile/core/models/app_settings.dart';
import 'package:nankana_distributers_mobile/core/network/api_client.dart';
import 'package:nankana_distributers_mobile/core/network/api_endpoints.dart';
import 'package:nankana_distributers_mobile/core/network/network_providers.dart';
import 'package:nankana_distributers_mobile/core/settings/app_settings_controller.dart';
import 'package:nankana_distributers_mobile/core/widgets/buttons/app_button.dart';
import 'package:nankana_distributers_mobile/features/account/edit_profile_screen.dart';
import 'package:nankana_distributers_mobile/features/auth/register_screen.dart';
import 'package:nankana_distributers_mobile/features/auth/widgets/auth_text_field.dart';

const _areas = {
  'customer_areas': [
    {'value': 'guru-bazar', 'label': 'Guru Bazar'},
    {'value': 'railway-road', 'label': 'Railway Road'},
  ],
};
const _user = {
  'id': 1,
  'name': 'Ali Khan',
  'phone': '03001234567',
  'status': 'active',
  'area': 'guru-bazar',
};

void main() {
  testWidgets(
    'signup retries loading areas and requires a selection',
    (tester) async {
      var settingsAttempts = 0;
      Object? registration;
      final dio = Dio();
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            switch (options.path) {
              case ApiEndpoints.settings:
                settingsAttempts++;
                _reply(
                  handler,
                  options,
                  _areas,
                  status: settingsAttempts == 1 ? 503 : 200,
                );
              case ApiEndpoints.authRegister:
                registration = options.data;
                _reply(handler, options, {
                  'token': 'signup-token',
                  'user': _user,
                }, status: 201);
              default:
                fail('Unexpected request: ${options.path}');
            }
          },
        ),
      );
      final container = _container(dio);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: const RegisterScreen(),
            routes: {AppRoutes.home: (_) => const Text('Signed in')},
          ),
        ),
      );
      await tester.pumpAndSettle();

      await _enter(tester, 'Full Name', 'Ali Khan');
      await _enter(tester, 'Phone Number', '03001234567');
      final retry = find.text('Retry');
      await tester.ensureVisible(retry);
      await tester.tap(retry);
      await tester.pumpAndSettle();
      expect(settingsAttempts, 2);
      expect(
        tester.widget<TextField>(_field('Full Name')).controller?.text,
        'Ali Khan',
      );

      await _enter(tester, 'Password', 'password1');
      await _enter(tester, 'Confirm Password', 'password1');
      final create = find.widgetWithText(AppButton, 'Create account');
      await tester.ensureVisible(create);
      await tester.tap(create);
      await tester.pumpAndSettle();
      expect(find.text('Select your area.'), findsOneWidget);
      expect(registration, isNull);

      await _selectArea(tester, 'Guru Bazar');
      await _enter(tester, 'Shop or Business Name', 'Ali & Sons');
      await tester.ensureVisible(create);
      await tester.tap(create);
      await tester.pumpAndSettle();
      expect(find.text('Signed in'), findsOneWidget);
      final payload = registration as Map;
      expect(payload['area'], 'guru-bazar');
      expect(payload['account_type'], 'shop');
      expect(payload['shop_name'], 'Ali & Sons');
      await tester.pumpAndSettle(const Duration(seconds: 3));
    },
    variant: TargetPlatformVariant({TargetPlatform.iOS}),
  );

  testWidgets(
    'profile prefills the saved details and supports clearing the shop name',
    (tester) async {
      final dio = Dio();
      Object? update;
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            expect(options.path, ApiEndpoints.authProfile);
            final saved = {
              ..._user,
              'area': 'railway-road',
              'shop_name': null,
            };
            if (options.method == 'GET') {
              // The profile is fetched again after saving.
              _reply(
                handler,
                options,
                update == null ? {..._user, 'shop_name': 'Ali & Sons'} : saved,
              );
            } else {
              expect(options.method, 'PATCH');
              update = options.data;
              _reply(handler, options, saved);
            }
          },
        ),
      );
      final container = _container(dio, withSettings: true);
      final session = container.read(sessionControllerProvider.notifier);
      await session.setAuthenticated('profile-token');
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: EditProfileScreen()),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Guru Bazar'), findsOneWidget);

      const shopLabel = 'Shop or Business Name (Optional)';
      final shopField = _field(shopLabel);
      await tester.ensureVisible(shopField);
      expect(
        tester.widget<TextField>(shopField).controller?.text,
        'Ali & Sons',
      );
      await _selectArea(tester, 'Railway Road');
      await _enter(tester, shopLabel, '');
      await tester.tap(find.widgetWithText(AppButton, 'Save'));
      await tester.pumpAndSettle();

      expect((update as Map)['area'], 'railway-road');
      expect(update, containsPair('shop_name', null));
      final saved = container.read(sessionControllerProvider).user;
      expect(saved?.area, 'railway-road');
      expect(saved?.shopName, isNull);
      await tester.pumpAndSettle(const Duration(seconds: 3));
    },
  );
}

ProviderContainer _container(Dio dio, {bool withSettings = false}) {
  final container = ProviderContainer(
    overrides: [
      tokenStorageProvider.overrideWithValue(MemoryTokenStorage()),
      apiClientProvider.overrideWithValue(
        ApiClient(dio: dio, config: AppConfig.production),
      ),
      if (withSettings)
        appSettingsProvider.overrideWithValue(AppSettings.fromJson(_areas)),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

void _reply(
  RequestInterceptorHandler handler,
  RequestOptions options,
  Object data, {
  int status = 200,
}) {
  handler.resolve(
    Response(
      requestOptions: options,
      statusCode: status,
      data: {'success': status < 300, 'data': data},
    ),
  );
}

Finder _field(String label) => find.descendant(
  of: find.byWidgetPredicate(
    (widget) => widget is AuthTextField && widget.label == label,
  ),
  matching: find.byType(TextField),
);

Future<void> _enter(WidgetTester tester, String label, String value) async {
  final field = _field(label);
  await tester.ensureVisible(field);
  await tester.enterText(field, value);
  await tester.pumpAndSettle();
}

Future<void> _selectArea(WidgetTester tester, String label) async {
  final area = find.byType(DropdownButtonFormField<String>);
  await tester.ensureVisible(area);
  await tester.pumpAndSettle();
  await tester.tap(area);
  await tester.pumpAndSettle();
  await tester.tap(find.text(label).last);
  await tester.pumpAndSettle();
}
