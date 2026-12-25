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

/// Login — Figma `1:322`.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _phone = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;
  bool _remember = true;
  bool _phoneHasError = false;
  bool _passwordHasError = false;
  bool _submitting = false;

  @override
  void dispose() {
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  bool _validate() {
    final phone = normalizePhone(_phone.text);
    final password = _password.text;

    final phoneInvalid = !isValidPakistanPhone(phone);
    final passwordInvalid = password.isEmpty;

    setState(() {
      _phoneHasError = phoneInvalid;
      _passwordHasError = passwordInvalid;
    });

    return !phoneInvalid && !passwordInvalid;
  }

  Future<void> _submit() async {
    if (_submitting || !_validate()) return;

    setState(() => _submitting = true);
    try {
      final user = await ref
          .read(authControllerProvider)
          .login(phone: normalizePhone(_phone.text), password: _password.text);
      if (!mounted) return;
      Navigator.of(context).pushNamedAndRemoveUntil(
        user.mustChangePassword ? AppRoutes.changePassword : AppRoutes.home,
        (_) => false,
        arguments: user.mustChangePassword ? {'forced': true} : null,
      );
    } on ForbiddenException catch (error) {
      if (!mounted) return;
      AppToast.error(
        context,
        title: 'Account unavailable',
        message: error.displayMessage,
      );
    } on ValidationException catch (error) {
      if (!mounted) return;
      AppToast.error(
        context,
        title: 'Invalid credentials',
        message: error.displayMessage,
      );
    } on ApiException catch (error) {
      if (!mounted) return;
      AppToast.error(
        context,
        title: 'Sign in failed',
        message: presentApiError(error),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppPalette.of(context).pageBackgroundCool,
      appBar: const AppBackTopBar(title: 'Login'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 32),
        children: [
          Container(
            padding: const EdgeInsets.all(25),
            decoration: BoxDecoration(
              color: AppPalette.of(context).surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppPalette.of(
                  context,
                ).borderDefault.withValues(alpha: 0.3),
              ),
              boxShadow: AppShadows.soft,
            ),
            child: Column(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: AppPalette.of(context).surfaceMuted,
                    borderRadius: AppRadius.smRadius,
                    border: Border.all(
                      color: AppPalette.of(
                        context,
                      ).borderDefault.withValues(alpha: 0.2),
                    ),
                  ),
                  child: Icon(
                    Icons.inventory_2_outlined,
                    color: AppPalette.of(context).brandPrimary,
                    size: 28,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Welcome Back',
                  style: AppTypography.h4(
                    color: AppPalette.of(context).textInk,
                  ).copyWith(fontSize: 20, height: 28 / 20),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Sign in to manage your inventory and orders.',
                  style: AppTypography.bodyRegular(
                    color: AppPalette.of(context).textSecondary,
                  ),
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
                  errorText:
                      'Enter an 11-digit Pakistani mobile number, e.g. 03001234567.',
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
                      color: AppPalette.of(context).textSecondary,
                    ),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  ),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: _submitting
                        ? null
                        : () => Navigator.of(
                            context,
                          ).pushNamed(AppRoutes.forgotPassword),
                    child: Text(
                      'Forgot password?',
                      style: AppTypography.caption(
                        color: AppPalette.of(context).brandDark,
                      ).copyWith(fontWeight: FontWeight.w500),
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
                        onChanged: _submitting
                            ? null
                            : (v) => setState(() => _remember = v ?? false),
                        side: BorderSide(
                          color: AppPalette.of(context).borderDefault,
                        ),
                        activeColor: AppPalette.of(context).brandPrimary,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        'Remember me on this device',
                        style: AppTypography.bodyRegular(
                          color: AppPalette.of(context).textSecondary,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),
                AppButton(
                  label: 'Sign in',
                  trailingIcon: Icons.login,
                  isLoading: _submitting,
                  onPressed: _submitting ? null : _submit,
                ),
                const SizedBox(height: AppSpacing.lg),
                AppButton(
                  label: 'Create account',
                  variant: AppButtonVariant.secondary,
                  onPressed: _submitting
                      ? null
                      : () =>
                            Navigator.of(context).pushNamed(AppRoutes.register),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xxl),
          Center(
            child: TextButton(
              onPressed: _submitting
                  ? null
                  : () => Navigator.of(context).pushNamedAndRemoveUntil(
                      AppRoutes.home,
                      (_) => false,
                      arguments: true,
                    ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Continue as guest',
                    style: AppTypography.bodySemibold(
                      color: AppPalette.of(context).textSecondary,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    Icons.arrow_forward,
                    size: 12,
                    color: AppPalette.of(context).textSecondary,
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
