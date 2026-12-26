import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/app_routes.dart';
import '../../core/auth/session_controller.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/buttons/app_button.dart';
import '../../core/widgets/navigation/app_top_bar.dart';
import 'phone_verification_controller.dart';

/// Verifies the account's number by sending a code over WhatsApp.
class PhoneVerificationScreen extends ConsumerStatefulWidget {
  const PhoneVerificationScreen({super.key});

  @override
  ConsumerState<PhoneVerificationScreen> createState() =>
      _PhoneVerificationScreenState();
}

class _PhoneVerificationScreenState
    extends ConsumerState<PhoneVerificationScreen>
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
