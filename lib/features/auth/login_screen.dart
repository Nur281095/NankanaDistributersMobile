import 'package:flutter/material.dart';

import '../../app/app_routes.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/buttons/app_button.dart';
import '../../core/widgets/feedback/app_toast.dart';
import '../../core/widgets/navigation/app_top_bar.dart';
import 'widgets/auth_text_field.dart';

/// Login — Figma `1:322`. Default state is a clean form; API errors use
/// [AppToast], field validation uses red borders only.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phone = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;
  bool _remember = false;
  bool _phoneHasError = false;
  bool _passwordHasError = false;

  @override
  void dispose() {
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  bool _validate() {
    final phone = _phone.text.trim();
    final password = _password.text;

    final phoneInvalid = phone.isEmpty || phone.length < 11;
    final passwordInvalid = password.isEmpty;

    setState(() {
      _phoneHasError = phoneInvalid;
      _passwordHasError = passwordInvalid;
    });

    return !phoneInvalid && !passwordInvalid;
  }

  Future<void> _submit() async {
    if (!_validate()) return;

    // Phase 1 UI-only: simulate an API failure for demo credentials.
    if (_password.text == 'wrongpassword') {
      AppToast.error(
        context,
        title: 'Invalid credentials',
        message:
            'The phone number or password you entered is incorrect. Please try again.',
      );
      return;
    }

    if (!mounted) return;
    Navigator.of(context).pushReplacementNamed(AppRoutes.home);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.pageBackgroundCool,
      appBar: const AppBackTopBar(title: 'Login'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 32),
        children: [
          Container(
            padding: const EdgeInsets.all(25),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.borderDefault.withValues(alpha: 0.3),
              ),
              boxShadow: AppShadows.soft,
            ),
            child: Column(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceMuted,
                    borderRadius: AppRadius.smRadius,
                    border: Border.all(
                      color: AppColors.borderDefault.withValues(alpha: 0.2),
                    ),
                  ),
                  child: const Icon(
                    Icons.inventory_2_outlined,
                    color: AppColors.brandPrimary,
                    size: 28,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Welcome Back',
                  style: AppTypography.h4(color: AppColors.textInk)
                      .copyWith(fontSize: 20, height: 28 / 20),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Sign in to manage your inventory and orders.',
                  style: AppTypography.bodyRegular(),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.xxl),
                AuthTextField(
                  label: 'Phone Number',
                  controller: _phone,
                  hintText: '03XXXXXXXXX',
                  leadingIcon: Icons.phone_android,
                  keyboardType: TextInputType.phone,
                  hasError: _phoneHasError,
                  onChanged: (_) {
                    if (_phoneHasError) {
                      setState(() => _phoneHasError = false);
                    }
                  },
                ),
                const SizedBox(height: AppSpacing.lg),
                AuthTextField(
                  label: 'Password',
                  controller: _password,
                  hintText: 'Enter password',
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
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () =>
                        Navigator.of(context).pushNamed(AppRoutes.forgotPassword),
                    child: Text(
                      'Forgot password?',
                      style: AppTypography.caption(color: AppColors.brandDark)
                          .copyWith(fontWeight: FontWeight.w500),
                    ),
                  ),
                ),
                Row(
                  children: [
                    SizedBox(
                      width: 20,
                      height: 20,
                      child: Checkbox(
                        value: _remember,
                        onChanged: (v) => setState(() => _remember = v ?? false),
                        side: const BorderSide(color: AppColors.borderDefault),
                        activeColor: AppColors.brandPrimary,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      'Remember me on this device',
                      style: AppTypography.bodyRegular(),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),
                AppButton(
                  label: 'Sign in',
                  trailingIcon: Icons.login,
                  onPressed: _submit,
                ),
                const SizedBox(height: AppSpacing.lg),
                AppButton(
                  label: 'Create account',
                  variant: AppButtonVariant.secondary,
                  onPressed: () =>
                      Navigator.of(context).pushNamed(AppRoutes.register),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xxl),
          Center(
            child: TextButton(
              onPressed: () => Navigator.of(context)
                  .pushReplacementNamed(AppRoutes.home, arguments: true),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Continue as guest',
                    style: AppTypography.bodySemibold(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.arrow_forward,
                    size: 12,
                    color: AppColors.textSecondary,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
