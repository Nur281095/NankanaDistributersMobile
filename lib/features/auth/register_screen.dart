import 'package:flutter/material.dart';

import '../../app/app_routes.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/buttons/app_button.dart';
import '../../core/widgets/feedback/app_toast.dart';
import '../../core/widgets/navigation/app_top_bar.dart';
import 'widgets/auth_text_field.dart';

/// Register Account — Figma `1:389`.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _obscure = true;

  bool _nameHasError = false;
  bool _phoneHasError = false;
  bool _passwordHasError = false;
  bool _confirmHasError = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  bool _validate() {
    final nameInvalid = _name.text.trim().isEmpty;
    final phoneInvalid =
        _phone.text.trim().isEmpty || _phone.text.trim().length < 11;
    final password = _password.text;
    final passwordInvalid =
        password.isEmpty || password.length < 8 || !_hasLetterAndNumber(password);
    final confirmInvalid =
        _confirm.text.isEmpty || _confirm.text != _password.text;

    setState(() {
      _nameHasError = nameInvalid;
      _phoneHasError = phoneInvalid;
      _passwordHasError = passwordInvalid;
      _confirmHasError = confirmInvalid;
    });

    return !nameInvalid &&
        !phoneInvalid &&
        !passwordInvalid &&
        !confirmInvalid;
  }

  bool _hasLetterAndNumber(String value) {
    return RegExp(r'[A-Za-z]').hasMatch(value) && RegExp(r'\d').hasMatch(value);
  }

  Future<void> _submit() async {
    if (!_validate()) return;

    // Phase 1 UI-only: simulate duplicate phone API error.
    if (_phone.text.trim() == '03000000000') {
      AppToast.error(
        context,
        title: 'Registration failed',
        message: 'This phone number is already registered.',
      );
      return;
    }

    if (!mounted) return;
    AppToast.success(
      context,
      title: 'Account created',
      message: 'Welcome to Nankana Distributors.',
    );
    await Future<void>.delayed(const Duration(milliseconds: 400));
    if (!mounted) return;
    Navigator.of(context).pushReplacementNamed(AppRoutes.home);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.pageBackgroundCool,
      appBar: const AppBackTopBar(title: 'Nankana Distributors'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
        children: [
          Container(
            padding: const EdgeInsets.all(25),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE0E3E4)),
              boxShadow: AppShadows.soft,
            ),
            child: Column(
              children: [
                Text(
                  'Create account',
                  style: AppTypography.h1(color: AppColors.textInk),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Join Nankana Distributors to start ordering.',
                  style: AppTypography.bodyRegular(),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.xl),
                AuthTextField(
                  label: 'Full Name',
                  requiredMark: true,
                  controller: _name,
                  hintText: 'e.g. Ali Ahmed',
                  leadingIcon: Icons.person_outline,
                  hasError: _nameHasError,
                  onChanged: (_) {
                    if (_nameHasError) setState(() => _nameHasError = false);
                  },
                ),
                const SizedBox(height: AppSpacing.lg),
                AuthTextField(
                  label: 'Phone Number',
                  requiredMark: true,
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
                AuthTextField(
                  label: 'Email (Optional)',
                  controller: _email,
                  hintText: 'store@example.com',
                  leadingIcon: Icons.mail_outline,
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: AppSpacing.lg),
                AuthTextField(
                  label: 'Password',
                  requiredMark: true,
                  controller: _password,
                  hintText: 'Enter password',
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
                      color: AppColors.textSecondary,
                    ),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                AuthTextField(
                  label: 'Confirm Password',
                  requiredMark: true,
                  controller: _confirm,
                  hintText: 'Re-enter password',
                  leadingIcon: Icons.lock_reset,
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
                  label: 'Create account',
                  onPressed: _submit,
                ),
                const SizedBox(height: AppSpacing.lg),
                Text.rich(
                  TextSpan(
                    style: AppTypography.caption(),
                    children: [
                      const TextSpan(
                        text: 'By creating an account, you agree to our ',
                      ),
                      TextSpan(
                        text: 'Terms of Service',
                        style: AppTypography.caption(color: AppColors.brandDark)
                            .copyWith(
                          fontWeight: FontWeight.w500,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                      const TextSpan(text: ' and '),
                      TextSpan(
                        text: 'Privacy Policy',
                        style: AppTypography.caption(color: AppColors.brandDark)
                            .copyWith(
                          fontWeight: FontWeight.w500,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                      const TextSpan(text: '.'),
                    ],
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.lg),
                const Divider(color: Color(0xFFE0E3E4)),
                const SizedBox(height: AppSpacing.lg),
                Text.rich(
                  TextSpan(
                    style: AppTypography.bodyRegular(),
                    children: [
                      const TextSpan(text: 'Already have an account? '),
                      WidgetSpan(
                        alignment: PlaceholderAlignment.baseline,
                        baseline: TextBaseline.alphabetic,
                        child: GestureDetector(
                          onTap: () => Navigator.of(context)
                              .pushReplacementNamed(AppRoutes.login),
                          child: Text(
                            'Log in here',
                            style: AppTypography.bodySemibold(
                              color: AppColors.brandDark,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
