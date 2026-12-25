import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/app_routes.dart';
import '../../core/network/api_exception.dart';
import '../../core/network/error_presenter.dart';
import '../../core/theme/theme.dart';
import '../../core/utils/phone_validation.dart';
import '../../core/widgets/buttons/app_button.dart';
import '../../core/widgets/feedback/app_toast.dart';
import '../../core/widgets/navigation/app_top_bar.dart';
import 'data/auth_controller.dart';
import 'widgets/auth_text_field.dart';

/// Forgot Password — Figma `1:470`.
class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _phone = TextEditingController();
  bool _phoneHasError = false;
  bool _submitting = false;

  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
  }

  bool _validate() {
    final phoneInvalid = !isValidPakistanPhone(normalizePhone(_phone.text));
    setState(() => _phoneHasError = phoneInvalid);
    return !phoneInvalid;
  }

  Future<void> _continue() async {
    if (_submitting || !_validate()) return;

    setState(() => _submitting = true);
    final phone = normalizePhone(_phone.text);
    try {
      final message = await ref
          .read(authControllerProvider)
          .forgotPassword(phone: phone);
      if (!mounted) return;
      AppToast.success(
        context,
        title: 'Check your email',
        message:
            message ??
            'If an account exists, a one-time code (OTP) has been sent to its registered email address.',
      );
      await Future<void>.delayed(const Duration(milliseconds: 350));
      if (!mounted) return;
      Navigator.of(
        context,
      ).pushNamed(AppRoutes.resetPassword, arguments: phone);
    } on ApiException catch (error) {
      if (!mounted) return;
      AppToast.error(
        context,
        title: 'Request failed',
        message: presentApiError(error),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppPalette.of(context).pageBackground,
      appBar: const AppBackTopBar(title: 'Forgot Password'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 32),
        children: [
          Container(
            padding: const EdgeInsets.all(25),
            decoration: BoxDecoration(
              color: AppPalette.of(context).surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppPalette.of(context).borderDefault),
              boxShadow: AppShadows.soft,
            ),
            child: Column(
              children: [
                Icon(
                  Icons.lock_reset,
                  size: 40,
                  color: AppPalette.of(context).brandPrimary,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Reset Your Password',
                  style: AppTypography.h4(
                    color: AppPalette.of(context).textInk,
                  ).copyWith(fontSize: 20, height: 28 / 20),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Enter your registered phone number below. '
                  "If an account exists, we'll send a one-time code (OTP) "
                  'to its registered email address so you can create a new password.',
                  style: AppTypography.bodyRegular(
                    color: AppPalette.of(context).textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.xl),
                AuthTextField(
                  label: 'Phone Number',
                  controller: _phone,
                  hintText: '03XXXXXXXXX',
                  leadingIcon: Icons.phone_android,
                  keyboardType: TextInputType.phone,
                  hasError: _phoneHasError,
                  onChanged: (_) {
                    if (_phoneHasError) setState(() => _phoneHasError = false);
                  },
                ),
                const SizedBox(height: AppSpacing.lg),
                AppButton(
                  label: 'Continue',
                  variant: AppButtonVariant.brandFilled,
                  trailingIcon: Icons.arrow_forward,
                  isLoading: _submitting,
                  onPressed: _submitting ? null : _continue,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
