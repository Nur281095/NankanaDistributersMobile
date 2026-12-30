import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../../../core/network/network_providers.dart';

/// Payload of `POST /api/v1/auth/phone-verification`.
class PhoneVerificationCode {
  const PhoneVerificationCode({required this.waUrl, this.expiresAt});

  /// Opens WhatsApp with the code message ready to send.
  final String waUrl;
  final DateTime? expiresAt;

  factory PhoneVerificationCode.fromJson(Map<String, dynamic> json) {
    return PhoneVerificationCode(
      waUrl: json['wa_url'] as String? ?? '',
      expiresAt: DateTime.tryParse(json['expires_at'] as String? ?? ''),
    );
  }
}

/// Payload of `GET /api/v1/auth/phone-verification`.
class PhoneVerificationStatus {
  const PhoneVerificationStatus({
    required this.verified,
    this.verifiedAt,
    this.failureReason,
  });

  final bool verified;
  final DateTime? verifiedAt;

  /// `expired`, `sender_missing`, `sender_mismatch` or null.
  final String? failureReason;

  factory PhoneVerificationStatus.fromJson(Map<String, dynamic> json) {
    return PhoneVerificationStatus(
      verified: json['verified'] == true,
      verifiedAt: DateTime.tryParse(json['verified_at'] as String? ?? ''),
      failureReason: json['failure_reason'] as String?,
    );
  }
}

/// Authenticated WhatsApp phone verification API.
class PhoneVerificationApi {
  PhoneVerificationApi(this._client);

  final ApiClient _client;

  Future<PhoneVerificationCode> requestCode() async {
    final response = await _client.post<PhoneVerificationCode>(
      ApiEndpoints.phoneVerification,
      fromData: (raw) => PhoneVerificationCode.fromJson(_asMap(raw)),
    );
    return response.data;
  }

  Future<PhoneVerificationStatus> status() async {
    final response = await _client.get<PhoneVerificationStatus>(
      ApiEndpoints.phoneVerification,
      fromData: (raw) => PhoneVerificationStatus.fromJson(_asMap(raw)),
    );
    return response.data;
  }

  /// Proves the number with a Firebase ID token.
  Future<void> verifyFirebase(String idToken) async {
    await _client.post<Object?>(
      ApiEndpoints.phoneVerificationFirebase,
      data: {'id_token': idToken},
      fromData: (raw) => raw,
    );
  }

  static Map<String, dynamic> _asMap(Object? raw) {
    if (raw is! Map) {
      throw FormatException(
        'Expected phone verification object, got ${raw.runtimeType}',
      );
    }
    return Map<String, dynamic>.from(raw);
  }
}

final phoneVerificationApiProvider = Provider<PhoneVerificationApi>((ref) {
  return PhoneVerificationApi(ref.watch(apiClientProvider));
});

/// A failed OTP step, with copy that can be shown to the user.
class PhoneOtpException implements Exception {
  const PhoneOtpException(this.message);

  final String message;
}

/// Firebase phone sign-in, used only to prove ownership of a number.
abstract interface class PhoneOtpService {
  /// Sends an SMS to [phone] (+92 form). [onAutoVerified] fires when Android
  /// verifies by itself and hands over the Firebase ID token.
  Future<void> sendCode({
    required String phone,
    int? resendToken,
    required void Function(String verificationId, int? resendToken) onCodeSent,
    required void Function(Future<String> Function() idToken) onAutoVerified,
    required void Function(String message) onFailed,
  });

  /// Returns the Firebase ID token for the typed code.
  Future<String> idTokenForCode(String verificationId, String code);

  Future<void> signOut();
}

class FirebasePhoneOtpService implements PhoneOtpService {
  Future<FirebaseAuth> _auth() async {
    if (Firebase.apps.isEmpty) await Firebase.initializeApp();
    return FirebaseAuth.instance;
  }

  @override
  Future<void> sendCode({
    required String phone,
    int? resendToken,
    required void Function(String verificationId, int? resendToken) onCodeSent,
    required void Function(Future<String> Function() idToken) onAutoVerified,
    required void Function(String message) onFailed,
  }) async {
    try {
      final auth = await _auth();
      await auth.verifyPhoneNumber(
        phoneNumber: phone,
        forceResendingToken: resendToken,
        timeout: const Duration(seconds: 60),
        verificationCompleted: (credential) =>
            onAutoVerified(() => _signIn(credential)),
        verificationFailed: (error) => onFailed(_message(error.code)),
        codeSent: onCodeSent,
        codeAutoRetrievalTimeout: (_) {},
      );
    } on FirebaseException catch (error) {
      onFailed(_message(error.code));
    } catch (_) {
      onFailed(_message(''));
    }
  }

  @override
  Future<String> idTokenForCode(String verificationId, String code) {
    return _signIn(
      PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: code,
      ),
    );
  }

  Future<String> _signIn(AuthCredential credential) async {
    try {
      final result = await (await _auth()).signInWithCredential(credential);
      final token = await result.user?.getIdToken();
      if (token == null) throw PhoneOtpException(_message(''));
      return token;
    } on FirebaseException catch (error) {
      throw PhoneOtpException(_message(error.code));
    }
  }

  @override
  Future<void> signOut() async => (await _auth()).signOut();

  static String _message(String code) => switch (code) {
    'invalid-verification-code' => 'That code is not correct. Check the SMS.',
    'session-expired' => 'That code has expired. Send a new one.',
    'invalid-phone-number' => 'This phone number is not valid. Change it.',
    'too-many-requests' ||
    'quota-exceeded' => 'Too many attempts. Please try again later.',
    'network-request-failed' => 'No internet connection. Please try again.',
    _ => 'Could not verify your phone. Please try again.',
  };
}

final phoneOtpServiceProvider = Provider<PhoneOtpService>((ref) {
  return FirebasePhoneOtpService();
});
