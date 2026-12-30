import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/auth/session_controller.dart';
import '../../core/network/api_exception.dart';
import '../../core/network/error_presenter.dart';
import '../../core/utils/phone_validation.dart';
import '../auth/data/auth_controller.dart';
import 'data/phone_verification_api.dart';

/// Android verifies by SMS code; iOS keeps the WhatsApp flow.
final phoneVerificationUsesFirebaseProvider = Provider<bool>((ref) {
  return !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
});

/// Opens the `wa_url`; returns false when nothing could open it.
final whatsAppLauncherProvider = Provider<Future<bool> Function(Uri)>((ref) {
  return (uri) => launchUrl(uri, mode: LaunchMode.externalApplication);
});

enum PhoneVerificationStep {
  start,
  waiting,
  verified,
  expired,
  senderMismatch,
  senderHidden,
  whatsAppFailed,
}

class PhoneVerificationState {
  const PhoneVerificationState({
    this.step = PhoneVerificationStep.start,
    this.codeRequested = false,
    this.requesting = false,
    this.checking = false,
    this.error,
  });

  final PhoneVerificationStep step;
  final bool codeRequested;
  final bool requesting;
  final bool checking;

  /// Message of the last failed API call.
  final String? error;

  bool get busy => requesting || checking;

  /// [error] is dropped unless passed again.
  PhoneVerificationState copyWith({
    PhoneVerificationStep? step,
    bool? codeRequested,
    bool? requesting,
    bool? checking,
    String? error,
  }) {
    return PhoneVerificationState(
      step: step ?? this.step,
      codeRequested: codeRequested ?? this.codeRequested,
      requesting: requesting ?? this.requesting,
      checking: checking ?? this.checking,
      error: error,
    );
  }
}

class PhoneVerificationController extends Notifier<PhoneVerificationState> {
  @override
  PhoneVerificationState build() => const PhoneVerificationState();

  /// Gets a new code and opens WhatsApp with it.
  Future<void> verifyOnWhatsApp() async {
    if (state.busy) return;
    state = state.copyWith(requesting: true);
    try {
      final code = await ref.read(phoneVerificationApiProvider).requestCode();
      if (!ref.mounted) return;
      final opened = await _open(code.waUrl);
      if (!ref.mounted) return;
      state = PhoneVerificationState(
        step: opened
            ? PhoneVerificationStep.waiting
            : PhoneVerificationStep.whatsAppFailed,
        codeRequested: true,
      );
    } on ApiException catch (error) {
      if (!ref.mounted) return;
      state = state.copyWith(requesting: false, error: presentApiError(error));
    }
  }

  Future<void> check() async {
    if (state.busy) return;
    state = state.copyWith(checking: true);
    try {
      final status = await ref.read(phoneVerificationApiProvider).status();
      if (!ref.mounted) return;
      if (status.verified) {
        await _refreshUser();
        if (!ref.mounted) return;
      }
      state = state.copyWith(
        checking: false,
        step: status.verified
            ? PhoneVerificationStep.verified
            : switch (status.failureReason) {
                'expired' => PhoneVerificationStep.expired,
                'sender_mismatch' => PhoneVerificationStep.senderMismatch,
                'sender_missing' => PhoneVerificationStep.senderHidden,
                _ => PhoneVerificationStep.waiting,
              },
      );
    } on ApiException catch (error) {
      if (!ref.mounted) return;
      state = state.copyWith(checking: false, error: presentApiError(error));
    }
  }

  Future<bool> _open(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null || url.isEmpty) return false;
    try {
      return await ref.read(whatsAppLauncherProvider)(uri);
    } catch (_) {
      return false;
    }
  }

  Future<void> _refreshUser() async {
    try {
      await ref.read(authControllerProvider).refreshProfile();
    } on ApiException {
      // Verified on the server; the profile catches up on the next refresh.
    }
  }
}

final phoneVerificationControllerProvider =
    NotifierProvider.autoDispose<
      PhoneVerificationController,
      PhoneVerificationState
    >(PhoneVerificationController.new);

class PhoneOtpState {
  const PhoneOtpState({
    this.sending = false,
    this.verifying = false,
    this.codeSent = false,
    this.verified = false,
    this.resendIn = 0,
    this.error,
  });

  final bool sending;
  final bool verifying;
  final bool codeSent;

  /// The server accepted the number.
  final bool verified;

  /// Seconds left before another SMS may be requested.
  final int resendIn;
  final String? error;

  /// [error] is dropped unless passed again.
  PhoneOtpState copyWith({
    bool? sending,
    bool? verifying,
    bool? codeSent,
    bool? verified,
    int? resendIn,
    String? error,
  }) {
    return PhoneOtpState(
      sending: sending ?? this.sending,
      verifying: verifying ?? this.verifying,
      codeSent: codeSent ?? this.codeSent,
      verified: verified ?? this.verified,
      resendIn: resendIn ?? this.resendIn,
      error: error,
    );
  }
}

class PhoneOtpController extends Notifier<PhoneOtpState> {
  static const _resendSeconds = 60;

  /// Bumped to ignore callbacks of an abandoned SMS request.
  int _attempt = 0;
  String? _sentTo;
  String? _verificationId;
  int? _resendToken;
  Timer? _timer;

  @override
  PhoneOtpState build() {
    ref.onDispose(() => _timer?.cancel());
    return const PhoneOtpState();
  }

  String get _phone =>
      normalizePhone(ref.read(sessionControllerProvider).user?.phone ?? '');

  /// Sends the first SMS, once per number.
  Future<void> start() async {
    if (_sentTo == _phone) return;
    reset();
    await send();
  }

  Future<void> send() async {
    if (state.sending || state.verifying || state.resendIn > 0) return;
    final phone = _phone;
    _sentTo = phone;
    if (!isValidPakistanPhone(phone)) {
      state = const PhoneOtpState(
        error: 'This phone number is not valid. Change it.',
      );
      return;
    }
    final attempt = ++_attempt;
    bool current() => ref.mounted && attempt == _attempt;
    state = state.copyWith(sending: true);
    await ref
        .read(phoneOtpServiceProvider)
        .sendCode(
          phone: '+92${phone.substring(1)}',
          resendToken: _resendToken,
          onCodeSent: (verificationId, resendToken) {
            if (!current()) return;
            _verificationId = verificationId;
            _resendToken = resendToken;
            state = state.copyWith(
              sending: false,
              codeSent: true,
              resendIn: _resendSeconds,
            );
            _countDown();
          },
          onAutoVerified: (idToken) {
            if (current()) unawaited(_verify(idToken));
          },
          onFailed: (message) {
            if (!current()) return;
            state = state.copyWith(sending: false, error: message);
          },
        );
  }

  Future<void> submit(String code) async {
    final verificationId = _verificationId;
    if (verificationId == null) return;
    if (!RegExp(r'^[0-9]{6}$').hasMatch(code)) {
      state = state.copyWith(error: 'Enter the 6-digit code.');
      return;
    }
    final otp = ref.read(phoneOtpServiceProvider);
    await _verify(() => otp.idTokenForCode(verificationId, code));
  }

  Future<void> _verify(Future<String> Function() idToken) async {
    if (state.verifying || state.verified) return;
    final otp = ref.read(phoneOtpServiceProvider);
    final api = ref.read(phoneVerificationApiProvider);
    state = state.copyWith(sending: false, verifying: true);
    try {
      await api.verifyFirebase(await idToken());
    } on PhoneOtpException catch (error) {
      return _fail(error.message);
    } on ApiException catch (error) {
      await _signOut(otp);
      return _fail(presentApiError(error));
    }
    if (ref.mounted) {
      _timer?.cancel();
      state = state.copyWith(verified: true, resendIn: 0);
      await refreshUser();
    }
    await _signOut(otp);
  }

  /// Also retries the profile refresh after a verified number.
  Future<void> refreshUser() async {
    if (!ref.mounted) return;
    state = state.copyWith(verifying: true);
    try {
      await ref.read(authControllerProvider).refreshProfile();
      if (ref.mounted) state = state.copyWith(verifying: false);
    } on ApiException catch (error) {
      _fail(presentApiError(error));
    }
  }

  void _fail(String message) {
    if (ref.mounted) state = state.copyWith(verifying: false, error: message);
  }

  Future<void> _signOut(PhoneOtpService otp) async {
    try {
      await otp.signOut();
    } catch (_) {
      // The Firebase session is never used by the app.
    }
  }

  /// Forgets the current code, e.g. on a new number or logout.
  void reset() {
    _attempt++;
    _timer?.cancel();
    _sentTo = null;
    _verificationId = null;
    _resendToken = null;
    state = const PhoneOtpState();
  }

  void _countDown() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final left = state.resendIn - 1;
      if (left <= 0) timer.cancel();
      state = state.copyWith(resendIn: left < 0 ? 0 : left, error: state.error);
    });
  }
}

final phoneOtpControllerProvider =
    NotifierProvider.autoDispose<PhoneOtpController, PhoneOtpState>(
      PhoneOtpController.new,
    );
