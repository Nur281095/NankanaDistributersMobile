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

/// Reset Password — Figma `1:1081`.
///
/// The API field is still `token`. The screen collects the 6-digit OTP sent by email.
class ResetPasswordScreen extends ConsumerStatefulWidget {
  const ResetPasswordScreen({super.key, this.phone = ''});

  final String phone;

  @override
  ConsumerState<ResetPasswordScreen> createState() =>
      _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends ConsumerState<ResetPasswordScreen> {
  late final TextEditingController _phone;
  final _token = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _obscure = true;
  bool _submitting = false;
  bool _resending = false;

  bool _tokenHasError = false;
  bool _passwordHasError = false;
  bool _confirmHasError = false;

  @override
  void initState() {
    super.initState();
    _phone = TextEditingController(text: widget.phone);
  }

  @override
  void dispose() {
    _phone.dispose();
    _token.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  bool _validate() {
    final tokenInvalid = !RegExp(r'^\d{6}$').hasMatch(_token.text.trim());
    final passwordInvalid = !isValidAppPassword(_password.text);
    final confirmInvalid =
        _confirm.text.isEmpty || _confirm.text != _password.text;

    setState(() {
      _tokenHasError = tokenInvalid;
      _passwordHasError = passwordInvalid;
      _confirmHasError = confirmInvalid;
    });

    return !tokenInvalid && !passwordInvalid && !confirmInvalid;
  }

  Future<void> _submit() async {
    if (_submitting || !_validate()) return;
    if (!isValidPakistanPhone(_phone.text)) {
      AppToast.error(
        context,
        title: 'Invalid phone',
        message: 'Please go back and enter a valid phone number.',
      );
      return;
    }

    setState(() => _submitting = true);
    try {
      final message = await ref
          .read(authControllerProvider)
          .resetPassword(
            phone: _phone.text.trim(),
            token: _token.text.trim(),
            password: _password.text,
            passwordConfirmation: _confirm.text,
          );
      if (!mounted) return;
      AppToast.success(
        context,
        title: 'Password updated',
        message: message ?? 'You can now sign in with your new password.',
      );
      await Future<void>.delayed(const Duration(milliseconds: 350));
      if (!mounted) return;
      Navigator.of(
        context,
      ).pushNamedAndRemoveUntil(AppRoutes.login, (_) => false);
    } on ValidationException catch (error) {
      if (!mounted) return;
      AppToast.error(
        context,
        title: 'Reset failed',
        message: error.displayMessage,
      );
    } on ApiException catch (error) {
      if (!mounted) return;
      AppToast.error(
        context,
        title: 'Reset failed',
        message: presentApiError(error),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _resend() async {
    if (_resending || _submitting) return;
    if (!isValidPakistanPhone(_phone.text)) {
      AppToast.error(
        context,
        title: 'Invalid phone',
        message: 'Please go back and enter a valid phone number.',
      );
      return;
    }

    setState(() => _resending = true);
    try {
      final message = await ref
          .read(authControllerProvider)
          .forgotPassword(phone: _phone.text.trim());
      if (!mounted) return;
      AppToast.warning(
        context,
        title: 'Email OTP resent',
        message:
            message ??
            'If an account exists, a new one-time code (OTP) has been sent to its registered email address.',
      );
    } on ApiException catch (error) {
      if (!mounted) return;
      AppToast.error(
        context,
        title: 'Resend failed',
        message: presentApiError(error),
      );
    } finally {
      if (mounted) setState(() => _resending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppPalette.of(context).pageBackground,
      appBar: const AppBackTopBar(title: 'Reset Password'),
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
                  Icons.lock_clock_outlined,
                  size: 30,
                  color: AppPalette.of(context).brandPrimary,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Create New Password',
                  style: AppTypography.h4(
                    color: AppPalette.of(context).textInk,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Enter the one-time code (OTP) from the email sent to your registered email address '
                  'and choose a new secure password.',
                  style: AppTypography.bodyRegular(
                    color: AppPalette.of(context).textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.xl),
                AuthTextField(
                  label: 'Registered Phone Number',
                  leadingIcon: Icons.phone_android,
                  readOnly: true,
                  controller: _phone,
                ),
                const SizedBox(height: AppSpacing.lg),
                AuthTextField(
                  label: 'One Time Code (OTP)',
                  controller: _token,
                  hintText: 'Enter OTP',
                  leadingIcon: Icons.pin_outlined,
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  hasError: _tokenHasError,
                  helperText:
                      '6-digit code sent to your registered email address',
                  onChanged: (_) {
                    if (_tokenHasError) setState(() => _tokenHasError = false);
                  },
                ),
                const SizedBox(height: AppSpacing.lg),
                Divider(color: AppPalette.of(context).borderDefault),
                const SizedBox(height: AppSpacing.lg),
                AuthTextField(
                  label: 'New Password',
                  controller: _password,
                  hintText: 'At least 8 characters',
                  leadingIcon: Icons.lock_outline,
                  obscureText: _obscure,
                  hasError: _passwordHasError,
                  helperText: 'Minimum 8 characters with letters and numbers',
                  onChanged: (_) {
                    if (_passwordHasError) {
                      setState(() => _passwordHasError = false);
                    }
                  },
                  trailing: IconButton(
                    icon: Icon(
                      _obscure ? Icons.visibility_off : Icons.visibility,
                      size: 18,
                      color: AppPalette.of(context).textSecondary,
                    ),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                AuthTextField(
                  label: 'Confirm Password',
                  controller: _confirm,
                  hintText: 'Re-enter new password',
                  leadingIcon: Icons.lock_outline,
                  obscureText: true,
                  hasError: _confirmHasError,
                  onChanged: (_) {
                    if (_confirmHasError) {
                      setState(() => _confirmHasError = false);
                    }
                  },
                ),
                const SizedBox(height: AppSpacing.lg),
                AppButton(
                  label: 'Update password',
                  variant: AppButtonVariant.brandFilled,
                  isLoading: _submitting,
                  onPressed: _submitting ? null : _submit,
                ),
                const SizedBox(height: AppSpacing.lg),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Didn't receive the email OTP? ",
                      style: AppTypography.bodyRegular(
                        color: AppPalette.of(context).textSecondary,
                      ),
                    ),
                    GestureDetector(
                      onTap: (_resending || _submitting) ? null : _resend,
                      child: Text(
                        _resending ? 'Sending…' : 'Resend email',
                        style: AppTypography.bodySemibold(
                          color: AppPalette.of(context).brandDark,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
