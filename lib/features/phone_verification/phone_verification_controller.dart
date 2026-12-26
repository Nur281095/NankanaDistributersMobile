import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/network/api_exception.dart';
import '../../core/network/error_presenter.dart';
import '../auth/data/auth_controller.dart';
import 'data/phone_verification_api.dart';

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
