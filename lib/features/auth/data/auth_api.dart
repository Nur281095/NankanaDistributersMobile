import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../../../core/models/user.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../../../core/network/api_exception.dart';

/// Customer auth endpoints under `/api/v1/auth/*`.
class AuthApi {
  AuthApi(this._client);

  final ApiClient _client;

  Future<AuthTokenResult> register({
    required String name,
    required String phone,
    required String password,
    required String passwordConfirmation,
    String? email,
    String? area,
    String? shopName,
    String? accountType,
  }) async {
    final trimmedShopName = shopName?.trim();
    final response = await _client.post<AuthTokenResult>(
      ApiEndpoints.authRegister,
      data: {
        'name': name,
        'phone': phone,
        'password': password,
        'password_confirmation': passwordConfirmation,
        if (email != null && email.isNotEmpty) 'email': email,
        'area': ?area,
        'account_type': ?accountType,
        if (trimmedShopName != null && trimmedShopName.isNotEmpty)
          'shop_name': trimmedShopName,
      },
      fromData: _parseAuthToken,
    );
    return response.data;
  }

  Future<AuthTokenResult> login({
    required String phone,
    required String password,
  }) async {
    final response = await _client.post<AuthTokenResult>(
      ApiEndpoints.authLogin,
      data: {'phone': phone, 'password': password},
      fromData: _parseAuthToken,
    );
    return response.data;
  }

  Future<void> logout() async {
    await _client.post<Object?>(
      ApiEndpoints.authLogout,
      fromData: (raw) => raw,
    );
  }

  /// Permanently removes the signed-in customer's account data.
  Future<void> deleteAccount() async {
    await _client.delete<Object?>(
      ApiEndpoints.authAccount,
      fromData: (raw) => raw,
    );
  }

  Future<String?> forgotPassword({required String phone}) async {
    final response = await _client.post<Object?>(
      ApiEndpoints.authForgotPassword,
      data: {'phone': phone},
      fromData: (raw) => raw,
    );
    return response.message;
  }

  Future<String?> resetPassword({
    required String phone,
    required String token,
    required String password,
    required String passwordConfirmation,
  }) async {
    final response = await _client.post<Object?>(
      ApiEndpoints.authResetPassword,
      data: {
        'phone': phone,
        'token': token,
        'password': password,
        'password_confirmation': passwordConfirmation,
      },
      fromData: (raw) => raw,
    );
    return response.message;
  }

  Future<User> profile() async {
    final response = await _client.get<User>(
      ApiEndpoints.authProfile,
      fromData: _parseUser,
    );
    return response.data;
  }

  Future<User> updateProfile({
    String? name,
    String? phone,
    String? email,
    String? area,
    String? shopName,
    String? password,
    String? passwordConfirmation,
    ({Uint8List bytes, String filename})? photo,
  }) async {
    final body = <String, dynamic>{};
    if (name != null) body['name'] = name;
    if (phone != null) body['phone'] = phone;
    if (email != null) body['email'] = email.isEmpty ? null : email;
    if (area != null) body['area'] = area;
    if (shopName != null) {
      final trimmedShopName = shopName.trim();
      body['shop_name'] = trimmedShopName.isEmpty ? null : trimmedShopName;
    }
    if (password != null) {
      body['password'] = password;
      body['password_confirmation'] = passwordConfirmation ?? password;
    }

    if (photo != null) {
      // PHP parses multipart uploads on POST; Laravel applies the method override.
      final response = await _client.post<User>(
        ApiEndpoints.authProfile,
        data: FormData.fromMap({
          ...body,
          '_method': 'PATCH',
          'photo': MultipartFile.fromBytes(
            photo.bytes,
            filename: photo.filename,
          ),
        }),
        options: Options(contentType: 'multipart/form-data'),
        fromData: _parseUser,
      );
      if (response.data.profilePhoto == null) {
        throw const ServerException(
          'The server did not save your photo. Please try again.',
        );
      }
      return response.data;
    }

    final response = await _client.patch<User>(
      ApiEndpoints.authProfile,
      data: body,
      fromData: _parseUser,
    );
    return response.data;
  }

  static AuthTokenResult _parseAuthToken(Object? raw) {
    if (raw is! Map) {
      throw FormatException(
        'Expected auth token object, got ${raw.runtimeType}',
      );
    }
    return AuthTokenResult.fromJson(Map<String, dynamic>.from(raw));
  }

  static User _parseUser(Object? raw) {
    if (raw is! Map) {
      throw FormatException('Expected user object, got ${raw.runtimeType}');
    }
    return User.fromJson(Map<String, dynamic>.from(raw));
  }
}
