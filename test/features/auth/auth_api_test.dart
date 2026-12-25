import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';
import 'package:nankana_distributers_mobile/core/auth/token_storage.dart';
import 'package:nankana_distributers_mobile/core/config/app_config.dart';
import 'package:nankana_distributers_mobile/core/network/api_client.dart';
import 'package:nankana_distributers_mobile/core/network/api_endpoints.dart';
import 'package:nankana_distributers_mobile/core/network/api_exception.dart';
import 'package:nankana_distributers_mobile/core/network/auth_interceptor.dart';
import 'package:nankana_distributers_mobile/features/auth/data/auth_api.dart';

void main() {
  late Dio dio;
  late DioAdapter adapter;
  late AuthApi authApi;

  const config = AppConfig(
    apiBaseUrl: 'https://nankanadistributors.com/api/v1',
    appUrl: 'https://nankanadistributors.com',
  );

  setUp(() {
    dio = ApiClient.createDio(
      config: config,
      authInterceptor: AuthInterceptor(
        tokenStorage: MemoryTokenStorage(),
        onUnauthorized: () async {},
      ),
    );
    adapter = DioAdapter(dio: dio);
    authApi = AuthApi(ApiClient(dio: dio, config: config));
  });

  Map<String, dynamic> userJson() => {
    'id': 1,
    'name': 'Ali Khan',
    'email': 'ali@example.com',
    'phone': '03001234567',
    'status': 'active',
    'email_verified_at': null,
    'created_at': '2026-01-01T00:00:00+00:00',
  };

  test('login parses token + user', () async {
    adapter.onPost(
      ApiEndpoints.authLogin,
      (server) => server.reply(200, {
        'success': true,
        'message': 'Login successful.',
        'data': {
          'token': 'plain|token',
          'token_type': 'Bearer',
          'user': userJson(),
        },
      }),
      data: Matchers.any,
    );

    final result = await authApi.login(
      phone: '03001234567',
      password: 'password1',
    );

    expect(result.token, 'plain|token');
    expect(result.user.phone, '03001234567');
    expect(result.user.name, 'Ali Khan');
  });

  test('register parses created payload', () async {
    adapter.onPost(
      ApiEndpoints.authRegister,
      (server) => server.reply(201, {
        'success': true,
        'message': 'Registration successful.',
        'data': {
          'token': 'new|token',
          'token_type': 'Bearer',
          'user': userJson(),
        },
      }),
      data: Matchers.any,
    );

    final result = await authApi.register(
      name: 'Ali Khan',
      phone: '03001234567',
      password: 'password1',
      passwordConfirmation: 'password1',
      email: 'ali@example.com',
    );

    expect(result.token, 'new|token');
    expect(result.user.id, 1);
  });

  test('login maps invalid credentials to ValidationException', () async {
    adapter.onPost(
      ApiEndpoints.authLogin,
      (server) => server.reply(422, {
        'success': false,
        'message': 'Invalid phone number or password.',
      }),
      data: Matchers.any,
    );

    expect(
      () => authApi.login(phone: '03001234567', password: 'bad'),
      throwsA(
        isA<ValidationException>().having(
          (e) => e.message,
          'message',
          contains('Invalid phone'),
        ),
      ),
    );
  });

  test('login maps blocked account to ForbiddenException', () async {
    adapter.onPost(
      ApiEndpoints.authLogin,
      (server) => server.reply(403, {
        'success': false,
        'message': 'Your account has been blocked. Please contact support.',
      }),
      data: Matchers.any,
    );

    expect(
      () => authApi.login(phone: '03001234567', password: 'password1'),
      throwsA(isA<ForbiddenException>()),
    );
  });

  test('forgotPassword returns generic success message', () async {
    adapter.onPost(
      ApiEndpoints.authForgotPassword,
      (server) => server.reply(200, {
        'success': true,
        'message':
            'If an account exists, a one-time code (OTP) has been sent to its registered email address.',
        'data': null,
      }),
      data: Matchers.any,
    );

    final message = await authApi.forgotPassword(phone: '03001234567');
    expect(message, contains('If an account exists'));
  });

  test('resetPassword succeeds', () async {
    adapter.onPost(
      ApiEndpoints.authResetPassword,
      (server) => server.reply(200, {
        'success': true,
        'message': 'Password has been reset successfully.',
        'data': null,
      }),
      data: Matchers.any,
    );

    final message = await authApi.resetPassword(
      phone: '03001234567',
      token: 'reset-token',
      password: 'newpass12',
      passwordConfirmation: 'newpass12',
    );
    expect(message, contains('reset successfully'));
  });

  test('profile parses user', () async {
    adapter.onGet(
      ApiEndpoints.authProfile,
      (server) => server.reply(200, {
        'success': true,
        'message': null,
        'data': userJson(),
      }),
    );

    final user = await authApi.profile();
    expect(user.phone, '03001234567');
    expect(user.isActive, isTrue);
  });

  test('profile saves a photo and details using multipart POST', () async {
    late RequestOptions request;
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          request = options;
          handler.next(options);
        },
      ),
    );
    adapter.onPost(
      ApiEndpoints.authProfile,
      (server) => server.reply(200, {
        'success': true,
        'data': {
          ...userJson(),
          'profile_photo': 'saved.jpg',
          'area': 'main-bazar',
          'shop_name': 'Ali & Sons',
        },
      }),
      data: Matchers.any,
    );

    final user = await authApi.updateProfile(
      name: 'Ali Khan',
      email: '',
      area: 'main-bazar',
      shopName: '  Ali & Sons  ',
      photo: (bytes: Uint8List.fromList([1, 2, 3]), filename: 'photo.jpg'),
    );

    final form = request.data as FormData;
    expect(request.method, 'POST');
    expect(request.contentType, startsWith('multipart/form-data'));
    expect(Map.fromEntries(form.fields), {
      '_method': 'PATCH',
      'name': 'Ali Khan',
      'email': '',
      'area': 'main-bazar',
      'shop_name': 'Ali & Sons',
    });
    expect(form.files.single.key, 'photo');
    expect(form.files.single.value.filename, 'photo.jpg');
    expect(form.files.single.value.length, 3);
    expect(user.profilePhoto, 'saved.jpg');
    expect(user.area, 'main-bazar');
    expect(user.shopName, 'Ali & Sons');
  });
}
