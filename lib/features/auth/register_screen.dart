import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/app_routes.dart';
import '../../core/config/app_config.dart';
import '../../core/network/api_exception.dart';
import '../../core/network/error_presenter.dart';
import '../../core/settings/app_settings_controller.dart';
import '../../core/theme/theme.dart';
import '../../core/utils/phone_validation.dart';
import '../../core/widgets/buttons/app_button.dart';
import '../../core/widgets/feedback/app_toast.dart';
import '../../core/widgets/navigation/app_top_bar.dart';
import '../account/widgets/customer_area_field.dart';
import '../phone_verification/phone_verification_controller.dart';
import 'data/auth_controller.dart';
import 'widgets/auth_text_field.dart';

/// Register Account — Figma `1:389`.
class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _shopName = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  final _areaField = GlobalKey();
  String? _area;
  String? _areaError;
  String _accountType = 'shop';
  bool _shopNameHasError = false;
  bool _obscure = true;
  bool _submitting = false;

  bool _nameHasError = false;
  bool _phoneHasError = false;
  bool _passwordHasError = false;
  bool _confirmHasError = false;

  Future<void> _openExternalPage(String url) async {
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    _shopName.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  bool _validate() {
    final nameInvalid = _name.text.trim().isEmpty;
    final phoneInvalid = !isValidPakistanPhone(normalizePhone(_phone.text));
    final shopNameInvalid =
        _accountType == 'shop' && _shopName.text.trim().isEmpty;
    final passwordInvalid = !isValidAppPassword(_password.text);
    final confirmInvalid =
        _confirm.text.isEmpty || _confirm.text != _password.text;
    final areas = ref.read(appSettingsProvider)?.customerAreas ?? const [];
    final areaInvalid = !areas.any((area) => area.value == _area);
    final detailsValid =
        !nameInvalid &&
        !phoneInvalid &&
        !shopNameInvalid &&
        !passwordInvalid &&
        !confirmInvalid;

    setState(() {
      _nameHasError = nameInvalid;
      _phoneHasError = phoneInvalid;
      _shopNameHasError = shopNameInvalid;
      _passwordHasError = passwordInvalid;
      _confirmHasError = confirmInvalid;
      _areaError = areaInvalid && areas.isNotEmpty ? 'Select your area.' : null;
    });

    final areaContext = _areaField.currentContext;
    if (detailsValid && areaInvalid && areaContext != null) {
      unawaited(Scrollable.ensureVisible(areaContext));
    }

    return detailsValid && !areaInvalid;
  }

  Future<void> _submit() async {
    if (_submitting || !_validate()) return;

    setState(() => _submitting = true);
    try {
      final email = _email.text.trim();
      final user = await ref
          .read(authControllerProvider)
          .register(
            name: _name.text.trim(),
            phone: normalizePhone(_phone.text),
            email: email.isEmpty ? null : email,
            area: _area,
            shopName: _accountType == 'shop' ? _shopName.text : null,
            accountType: _accountType,
            password: _password.text,
            passwordConfirmation: _confirm.text,
          );
      if (!mounted) return;
      AppToast.success(
        context,
        title: 'Account created',
        message: 'Welcome to Al Basit Traders.',
      );
      final verifyNow =
          !user.isCustomer &&
          ref.read(appSettingsProvider)?.shopVerificationRequired == true &&
          await _offerShopVerification();
      if (!mounted) return;
      // Android needs no push: the router blocks every screen until verified.
      final verifyPhone =
          !ref.read(phoneVerificationUsesFirebaseProvider) &&
          !user.phoneVerified &&
          ref.read(appSettingsProvider)?.phoneVerificationRequired == true;
      final navigator = Navigator.of(context);
      unawaited(
        navigator.pushNamedAndRemoveUntil(AppRoutes.home, (_) => false),
      );
      // One after the other, so the next screen does not start underneath.
      Future<void> openNextSteps() async {
        if (verifyPhone) {
          await navigator.pushNamed(AppRoutes.phoneVerification);
        }
        if (verifyNow) {
          await navigator.pushNamed(AppRoutes.shopVerification);
        } else if (user.isCustomer) {
          await navigator.pushNamed(
            AppRoutes.deliveryLocation,
            arguments: {'skippable': true},
          );
        }
      }

      unawaited(openNextSteps());
    } on ValidationException catch (error) {
      if (!mounted) return;
      setState(() => _areaError = error.errors['area']?.firstOrNull);
      AppToast.error(
        context,
        title: 'Registration failed',
        message: error.displayMessage,
      );
    } on ApiException catch (error) {
      if (!mounted) return;
      AppToast.error(
        context,
        title: 'Registration failed',
        message: presentApiError(error),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<bool> _offerShopVerification() async {
    final verify = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Verify your shop'),
        content: const Text(
          'Only verified shops can place orders. You can verify now or later '
          'from your account.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Later'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Verify now'),
          ),
        ],
      ),
    );
    return verify ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppPalette.of(context).pageBackgroundCool,
      appBar: const AppBackTopBar(title: 'Al Basit Traders'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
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
                Text(
                  'Create account',
                  style: AppTypography.h1(
                    color: AppPalette.of(context).textInk,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Join Al Basit Traders to start ordering.',
                  style: AppTypography.bodyRegular(
                    color: AppPalette.of(context).textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.xl),
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(
                        value: 'shop',
                        label: Text('Shop'),
                        icon: Icon(Icons.storefront_outlined),
                      ),
                      ButtonSegment(
                        value: 'customer',
                        label: Text('Customer'),
                        icon: Icon(Icons.person_outline),
                      ),
                    ],
                    selected: {_accountType},
                    onSelectionChanged: _submitting
                        ? null
                        : (value) => setState(() {
                            _accountType = value.first;
                            _shopNameHasError = false;
                          }),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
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
                  errorText:
                      'Enter an 11-digit Pakistani mobile number, e.g. 03001234567.',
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
                CustomerAreaField(
                  key: _areaField,
                  value: _area,
                  requiredMark: true,
                  errorText: _areaError,
                  onChanged: _submitting
                      ? null
                      : (value) {
                          setState(() {
                            _area = value;
                            _areaError = null;
                          });
                        },
                ),
                if (_accountType == 'shop') ...[
                  const SizedBox(height: AppSpacing.lg),
                  AuthTextField(
                    label: 'Shop or Business Name',
                    requiredMark: true,
                    controller: _shopName,
                    leadingIcon: Icons.storefront_outlined,
                    maxLength: 150,
                    hasError: _shopNameHasError,
                    errorText: 'Enter your shop name.',
                    onChanged: (_) {
                      if (_shopNameHasError) {
                        setState(() => _shopNameHasError = false);
                      }
                    },
                  ),
                ],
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
                      color: AppPalette.of(context).textSecondary,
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
                  isLoading: _submitting,
                  onPressed: _submitting ? null : _submit,
                ),
                const SizedBox(height: AppSpacing.lg),
                Text.rich(
                  TextSpan(
                    style: AppTypography.caption(
                      color: AppPalette.of(context).textSecondary,
                    ),
                    children: [
                      const TextSpan(
                        text: 'By creating an account, you agree to our ',
                      ),
                      WidgetSpan(
                        alignment: PlaceholderAlignment.baseline,
                        baseline: TextBaseline.alphabetic,
                        child: GestureDetector(
                          onTap: () => _openExternalPage(
                            AppConfig.fromEnvironment().termsOfServiceUrl,
                          ),
                          child: Text(
                            'Terms of Service',
                            style:
                                AppTypography.caption(
                                  color: AppPalette.of(context).brandDark,
                                ).copyWith(
                                  fontWeight: FontWeight.w500,
                                  decoration: TextDecoration.underline,
                                ),
                          ),
                        ),
                      ),
                      const TextSpan(text: ' and '),
                      WidgetSpan(
                        alignment: PlaceholderAlignment.baseline,
                        baseline: TextBaseline.alphabetic,
                        child: GestureDetector(
                          onTap: () => _openExternalPage(
                            AppConfig.fromEnvironment().privacyPolicyUrl,
                          ),
                          child: Text(
                            'Privacy Policy',
                            style:
                                AppTypography.caption(
                                  color: AppPalette.of(context).brandDark,
                                ).copyWith(
                                  fontWeight: FontWeight.w500,
                                  decoration: TextDecoration.underline,
                                ),
                          ),
                        ),
                      ),
                      const TextSpan(text: '.'),
                    ],
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.lg),
                Divider(color: AppPalette.of(context).borderDefault),
                const SizedBox(height: AppSpacing.lg),
                Text.rich(
                  TextSpan(
                    style: AppTypography.bodyRegular(
                      color: AppPalette.of(context).textSecondary,
                    ),
                    children: [
                      const TextSpan(text: 'Already have an account? '),
                      WidgetSpan(
                        alignment: PlaceholderAlignment.baseline,
                        baseline: TextBaseline.alphabetic,
                        child: GestureDetector(
                          onTap: _submitting
                              ? null
                              : () => Navigator.of(
                                  context,
                                ).pushReplacementNamed(AppRoutes.login),
                          child: Text(
                            'Log in here',
                            style: AppTypography.bodySemibold(
                              color: AppPalette.of(context).brandDark,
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
