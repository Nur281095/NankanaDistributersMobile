import 'package:flutter/material.dart';

import '../../app/app_routes.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/buttons/app_button.dart';
import '../../core/widgets/feedback/app_toast.dart';
import '../../core/widgets/navigation/app_top_bar.dart';
import 'widgets/auth_text_field.dart';

/// Forgot Password — Figma `1:470`.
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _phone = TextEditingController();
  bool _phoneHasError = false;

  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
  }

  bool _validate() {
    final phoneInvalid =
        _phone.text.trim().isEmpty || _phone.text.trim().length < 11;
    setState(() => _phoneHasError = phoneInvalid);
    return !phoneInvalid;
  }

  Future<void> _continue() async {
    if (!_validate()) return;

    // Phase 1 UI-only: simulate unknown phone API error.
    if (_phone.text.trim() == '03000000000') {
      AppToast.error(
        context,
        title: 'Phone not found',
        message: 'No account is registered with this phone number.',
      );
      return;
    }

    if (!mounted) return;
    AppToast.success(
      context,
      title: 'OTP sent',
      message: 'Check your phone for the verification code.',
    );
    await Future<void>.delayed(const Duration(milliseconds: 400));
    if (!mounted) return;
    Navigator.of(context).pushNamed(
      AppRoutes.resetPassword,
      arguments: _phone.text.trim(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: const AppBackTopBar(title: 'Forgot Password'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 32),
        children: [
          Container(
            padding: const EdgeInsets.all(25),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.borderDefault),
              boxShadow: AppShadows.soft,
            ),
            child: Column(
              children: [
                const Icon(
                  Icons.lock_reset,
                  size: 40,
                  color: AppColors.brandPrimary,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Reset Your Password',
                  style: AppTypography.h4(color: AppColors.textInk)
                      .copyWith(fontSize: 20, height: 28 / 20),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  "Enter your registered phone number below.\n"
                  "We'll send you an OTP to verify your identity\n"
                  'and help you create a new password.',
                  style: AppTypography.bodyRegular(),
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
                  onPressed: _continue,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
