import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/app_routes.dart';
import '../../core/auth/session_controller.dart';
import '../../core/network/api_exception.dart';
import '../../core/network/error_presenter.dart';
import '../../core/theme/theme.dart';
import '../../core/utils/phone_validation.dart';
import '../../core/widgets/buttons/app_button.dart';
import '../../core/widgets/navigation/app_top_bar.dart';
import '../auth/data/auth_controller.dart';
import '../auth/widgets/auth_text_field.dart';
import 'phone_verification_controller.dart';

/// Verifies the account's number: SMS code on Android, WhatsApp on iOS.
class PhoneVerificationScreen extends ConsumerWidget {
  const PhoneVerificationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ref.watch(phoneVerificationUsesFirebaseProvider)
        ? const _OtpView()
        : const _WhatsAppView();
  }
}

class _WhatsAppView extends ConsumerStatefulWidget {
  const _WhatsAppView();

  @override
  ConsumerState<_WhatsAppView> createState() => _WhatsAppViewState();
}

class _WhatsAppViewState extends ConsumerState<_WhatsAppView>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    final current = ref.read(phoneVerificationControllerProvider);
    if (!current.codeRequested ||
        current.step == PhoneVerificationStep.verified) {
      return;
    }
    unawaited(ref.read(phoneVerificationControllerProvider.notifier).check());
  }

  Future<void> _changeNumber() async {
    final before = ref.read(sessionControllerProvider).user?.phone;
    await Navigator.of(context).pushNamed(AppRoutes.editProfile);
    if (!mounted) return;
    // A code requested for the old number no longer applies.
    if (ref.read(sessionControllerProvider).user?.phone != before) {
      ref.invalidate(phoneVerificationControllerProvider);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(phoneVerificationControllerProvider);
    final controller = ref.read(phoneVerificationControllerProvider.notifier);
    final user = ref.watch(sessionControllerProvider).user;
    final verified =
        state.step == PhoneVerificationStep.verified ||
        user?.phoneVerified == true;
    final palette = AppPalette.of(context);
    final message = verified
        ? 'Your phone number is verified.'
        : switch (state.step) {
            PhoneVerificationStep.start =>
              'Send us the ready-made WhatsApp message from this number.',
            PhoneVerificationStep.waiting =>
              'Waiting for your WhatsApp message. Send it, then tap '
                  '"I have sent it".',
            PhoneVerificationStep.expired =>
              'That code has expired. Get a new code and send it.',
            PhoneVerificationStep.senderMismatch =>
              'The message came from a different number. Send it from this '
                  'number, or change the number.',
            PhoneVerificationStep.senderHidden =>
              'WhatsApp hid your number, so we could not check it. Please '
                  'contact support.',
            PhoneVerificationStep.whatsAppFailed =>
              'WhatsApp could not open. Check that it is installed and try '
                  'again.',
            PhoneVerificationStep.verified => '',
          };

    return Scaffold(
      backgroundColor: palette.pageBackgroundCool,
      appBar: const AppBackTopBar(title: 'Verify phone'),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Icon(
            verified ? Icons.verified_outlined : Icons.phone_android,
            size: 48,
            color: palette.brandDark,
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            user?.phone ?? '',
            style: AppTypography.h3(color: palette.textInk),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            message,
            style: AppTypography.bodyRegular(color: palette.textSecondary),
            textAlign: TextAlign.center,
          ),
          if (!verified && state.error != null) ...[
            const SizedBox(height: AppSpacing.md),
            Text(
              state.error!,
              style: AppTypography.bodyRegular(color: palette.danger),
              textAlign: TextAlign.center,
            ),
          ],
          const SizedBox(height: AppSpacing.xl),
          if (verified)
            AppButton(
              label: 'Continue',
              onPressed: () => Navigator.of(context).maybePop(),
            )
          else ...[
            AppButton(
              label: state.step == PhoneVerificationStep.expired
                  ? 'Get a new code'
                  : 'Verify on WhatsApp',
              isLoading: state.requesting,
              onPressed: state.busy ? null : controller.verifyOnWhatsApp,
            ),
            if (state.codeRequested) ...[
              const SizedBox(height: AppSpacing.md),
              AppButton(
                label: 'I have sent it',
                variant: AppButtonVariant.brandFilled,
                isLoading: state.checking,
                onPressed: state.busy ? null : controller.check,
              ),
            ],
            if (state.step == PhoneVerificationStep.senderHidden) ...[
              const SizedBox(height: AppSpacing.md),
              AppButton(
                label: 'Contact support',
                variant: AppButtonVariant.secondary,
                onPressed: () =>
                    Navigator.of(context).pushNamed(AppRoutes.support),
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            AppButton(
              label: 'Change number',
              variant: AppButtonVariant.secondary,
              onPressed: state.busy ? null : _changeNumber,
            ),
            const SizedBox(height: AppSpacing.md),
            AppButton(
              label: 'Skip for now',
              variant: AppButtonVariant.ghost,
              onPressed: () => Navigator.of(context).maybePop(),
            ),
          ],
        ],
      ),
    );
  }
}

class _OtpView extends ConsumerStatefulWidget {
  const _OtpView();

  @override
  ConsumerState<_OtpView> createState() => _OtpViewState();
}

class _OtpViewState extends ConsumerState<_OtpView> {
  final _code = TextEditingController();
  bool _leaving = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || ref.read(sessionControllerProvider).user == null) return;
      if (ref.read(sessionControllerProvider).user!.phoneVerified) return;
      unawaited(ref.read(phoneOtpControllerProvider.notifier).start());
    });
  }

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _changeNumber() async {
    final phone = await showDialog<String>(
      context: context,
      builder: (_) => const _ChangeNumberDialog(),
    );
    if (phone == null || !mounted) return;
    final otp = ref.read(phoneOtpControllerProvider.notifier);
    try {
      await ref.read(authControllerProvider).updateProfile(phone: phone);
    } on ApiException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(presentApiError(error))));
      return;
    }
    if (!mounted) return;
    _code.clear();
    await otp.start();
  }

  Future<void> _logout() async {
    setState(() => _leaving = true);
    // This screen can be replaced while the session is being cleared.
    final navigator = Navigator.of(context);
    ref.read(phoneOtpControllerProvider.notifier).reset();
    try {
      await ref.read(authControllerProvider).logout();
    } on ApiException {
      // The local session is cleared either way.
    }
    unawaited(
      navigator.pushNamedAndRemoveUntil(AppRoutes.welcome, (_) => false),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(phoneOtpControllerProvider);
    final controller = ref.read(phoneOtpControllerProvider.notifier);
    final user = ref.watch(sessionControllerProvider).user;
    final done = user?.phoneVerified == true;
    final busy = state.verifying || _leaving;
    final palette = AppPalette.of(context);
    final message = done || state.verified
        ? 'Your phone number is verified.'
        : state.codeSent
        ? 'Enter the 6-digit code we sent you by SMS.'
        : state.sending
        ? 'Sending a code by SMS...'
        : 'We will send a code to this number by SMS.';

    return Scaffold(
      backgroundColor: palette.pageBackgroundCool,
      appBar: const AppBackTopBar(title: 'Verify phone'),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Icon(
            done ? Icons.verified_outlined : Icons.phone_android,
            size: 48,
            color: palette.brandDark,
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            user?.phone ?? '',
            style: AppTypography.h3(color: palette.textInk),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            message,
            style: AppTypography.bodyRegular(color: palette.textSecondary),
            textAlign: TextAlign.center,
          ),
          if (!done && state.error != null) ...[
            const SizedBox(height: AppSpacing.md),
            Text(
              state.error!,
              style: AppTypography.bodyRegular(color: palette.danger),
              textAlign: TextAlign.center,
            ),
          ],
          const SizedBox(height: AppSpacing.xl),
          if (done)
            AppButton(
              label: 'Continue',
              onPressed: () => Navigator.of(context).maybePop(),
            )
          else if (state.verified)
            AppButton(
              label: 'Continue',
              isLoading: state.verifying,
              onPressed: busy ? null : controller.refreshUser,
            )
          else ...[
            if (state.codeSent) ...[
              AuthTextField(
                label: 'SMS code',
                controller: _code,
                keyboardType: TextInputType.number,
                maxLength: 6,
                onChanged: (value) {
                  final digits = value.replaceAll(RegExp(r'[^0-9]'), '');
                  if (digits != value) _code.text = digits;
                },
              ),
              const SizedBox(height: AppSpacing.md),
              AppButton(
                label: 'Verify',
                isLoading: state.verifying,
                onPressed: busy ? null : () => controller.submit(_code.text),
              ),
              const SizedBox(height: AppSpacing.md),
            ],
            AppButton(
              label: state.resendIn > 0
                  ? 'Resend code in ${state.resendIn}s'
                  : state.codeSent
                  ? 'Resend code'
                  : 'Send code',
              variant: AppButtonVariant.secondary,
              isLoading: state.sending,
              onPressed: busy || state.sending || state.resendIn > 0
                  ? null
                  : controller.send,
            ),
            const SizedBox(height: AppSpacing.md),
            AppButton(
              label: 'Change number',
              variant: AppButtonVariant.secondary,
              onPressed: busy ? null : _changeNumber,
            ),
            const SizedBox(height: AppSpacing.md),
            AppButton(
              label: 'Log out',
              variant: AppButtonVariant.ghost,
              isLoading: _leaving,
              onPressed: busy ? null : _logout,
            ),
          ],
        ],
      ),
    );
  }
}

class _ChangeNumberDialog extends StatefulWidget {
  const _ChangeNumberDialog();

  @override
  State<_ChangeNumberDialog> createState() => _ChangeNumberDialogState();
}

class _ChangeNumberDialogState extends State<_ChangeNumberDialog> {
  final _phone = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
  }

  void _save() {
    final phone = normalizePhone(_phone.text);
    if (!isValidPakistanPhone(phone)) {
      setState(() => _error = 'Enter a number like 03001234567.');
      return;
    }
    Navigator.of(context).pop(phone);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Change number'),
      content: TextField(
        controller: _phone,
        autofocus: true,
        keyboardType: TextInputType.phone,
        inputFormatters: [LengthLimitingTextInputFormatter(16)],
        decoration: InputDecoration(hintText: '03XXXXXXXXX', errorText: _error),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        TextButton(onPressed: _save, child: const Text('Save')),
      ],
    );
  }
}
