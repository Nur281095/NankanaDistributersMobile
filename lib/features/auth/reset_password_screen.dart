import 'package:flutter/material.dart';

import '../../app/app_routes.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/buttons/app_button.dart';
import '../../core/widgets/feedback/app_toast.dart';
import '../../core/widgets/navigation/app_top_bar.dart';
import 'widgets/auth_text_field.dart';

/// Reset Password — Figma `1:1081`.
class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key, this.phone = ''});

  final String phone;

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  late final TextEditingController _phone;
  final _code = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _obscure = true;

  bool _codeHasError = false;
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
    _code.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  bool _validate() {
    final codeInvalid = _code.text.trim().length != 6;
    final password = _password.text;
    final passwordInvalid = password.isEmpty || password.length < 8;
    final confirmInvalid =
        _confirm.text.isEmpty || _confirm.text != _password.text;

    setState(() {
      _codeHasError = codeInvalid;
      _passwordHasError = passwordInvalid;
      _confirmHasError = confirmInvalid;
    });

    return !codeInvalid && !passwordInvalid && !confirmInvalid;
  }

  Future<void> _submit() async {
    if (!_validate()) return;

    // Phase 1 UI-only: simulate invalid OTP API error.
    if (_code.text.trim() == '000000') {
      AppToast.error(
        context,
        title: 'Invalid code',
        message: 'The verification code you entered is incorrect.',
      );
      return;
    }

    if (!mounted) return;
    AppToast.success(
      context,
      title: 'Password updated',
      message: 'You can now sign in with your new password.',
    );
    await Future<void>.delayed(const Duration(milliseconds: 400));
    if (!mounted) return;
    Navigator.of(context).pushNamedAndRemoveUntil(
      AppRoutes.login,
      (route) => route.isFirst,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: const AppBackTopBar(title: 'Reset Password'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 32),
        children: [
          Container(
            padding: const EdgeInsets.all(25),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE0E2E0)),
              boxShadow: AppShadows.soft,
            ),
            child: Column(
              children: [
                const Icon(
                  Icons.lock_clock_outlined,
                  size: 30,
                  color: AppColors.brandPrimary,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Create New Password',
                  style: AppTypography.h4(color: AppColors.textInk),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Please enter your verification code and\n'
                  'choose a new secure password.',
                  style: AppTypography.bodyRegular(),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.xl),
                AuthTextField(
                  label: 'Registered Phone',
                  leadingIcon: Icons.phone_android,
                  readOnly: true,
                  controller: _phone,
                ),
                const SizedBox(height: AppSpacing.lg),
                AuthTextField(
                  label: 'Verification Code',
                  controller: _code,
                  hintText: 'Enter 6-digit code',
                  leadingIcon: Icons.pin_outlined,
                  keyboardType: TextInputType.number,
                  hasError: _codeHasError,
                  onChanged: (_) {
                    if (_codeHasError) setState(() => _codeHasError = false);
                  },
                ),
                const SizedBox(height: AppSpacing.lg),
                const Divider(color: Color(0xFFE0E3E4)),
                const SizedBox(height: AppSpacing.lg),
                AuthTextField(
                  label: 'New Password',
                  controller: _password,
                  hintText: 'At least 8 characters',
                  leadingIcon: Icons.lock_outline,
                  obscureText: _obscure,
                  hasError: _passwordHasError,
                  onChanged: (_) {
                    if (_passwordHasError) {
                      setState(() => _passwordHasError = false);
                    }
                  },
                  trailing: IconButton(
                    icon: Icon(
                      _obscure ? Icons.visibility_off : Icons.visibility,
                      size: 18,
                      color: AppColors.textSecondary,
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
                  onPressed: _submit,
                ),
                const SizedBox(height: AppSpacing.lg),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Didn't receive the code? ",
                      style: AppTypography.bodyRegular(),
                    ),
                    GestureDetector(
                      onTap: () {
                        AppToast.warning(
                          context,
                          title: 'OTP resent',
                          message: 'A new verification code has been sent.',
                        );
                      },
                      child: Text(
                        'Resend',
                        style: AppTypography.bodySemibold(
                          color: AppColors.brandDark,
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
