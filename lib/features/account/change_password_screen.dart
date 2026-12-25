import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/app_routes.dart';
import '../../core/network/error_presenter.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/buttons/app_button.dart';
import '../../core/widgets/feedback/app_toast.dart';
import '../../core/widgets/navigation/app_top_bar.dart';
import '../auth/data/auth_controller.dart';
import '../auth/logout_confirmation_sheet.dart';
import '../auth/widgets/auth_text_field.dart';

/// Change password via `PATCH /auth/profile` (password fields).
class ChangePasswordScreen extends ConsumerStatefulWidget {
  const ChangePasswordScreen({super.key, this.forced = false});

  factory ChangePasswordScreen.fromArgs(Object? args) =>
      ChangePasswordScreen(forced: args is Map && args['forced'] == true);

  /// The user must replace a temporary password: no way back, only logout.
  final bool forced;

  @override
  ConsumerState<ChangePasswordScreen> createState() =>
      _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends ConsumerState<ChangePasswordScreen> {
  final _newPassword = TextEditingController();
  final _confirmPassword = TextEditingController();

  bool _obscureNew = true;
  bool _obscureConfirm = true;
  bool _passwordError = false;
  bool _saving = false;

  @override
  void dispose() {
    _newPassword.dispose();
    _confirmPassword.dispose();
    super.dispose();
  }

  bool _validate() {
    final invalid =
        _newPassword.text.length < 8 ||
        _newPassword.text != _confirmPassword.text;
    setState(() => _passwordError = invalid);
    return !invalid;
  }

  Future<void> _save() async {
    if (!_validate()) {
      AppToast.error(
        context,
        title: 'Check your password',
        message: 'Enter a matching new password with at least 8 characters.',
      );
      return;
    }

    setState(() => _saving = true);
    try {
      await ref
          .read(authControllerProvider)
          .updateProfile(
            password: _newPassword.text,
            passwordConfirmation: _confirmPassword.text,
          );
      if (!mounted) return;
      AppToast.success(
        context,
        title: 'Password updated',
        message: 'Your password has been changed.',
      );
      if (widget.forced) {
        Navigator.of(
          context,
        ).pushNamedAndRemoveUntil(AppRoutes.home, (_) => false);
      } else {
        Navigator.of(context).maybePop();
      }
    } catch (error) {
      if (!mounted) return;
      AppToast.error(
        context,
        title: 'Update failed',
        message: presentApiError(error),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !widget.forced,
      child: _scaffold(context),
    );
  }

  Widget _scaffold(BuildContext context) {
    return Scaffold(
      backgroundColor: AppPalette.of(context).pageBackgroundCool,
      appBar: widget.forced
          ? AppBar(
              automaticallyImplyLeading: false,
              title: const Text('Change Password'),
              actions: [
                TextButton(
                  onPressed: _saving
                      ? null
                      : () => showLogoutConfirmation(context),
                  child: const Text('Logout'),
                ),
              ],
            )
          : const AppBackTopBar(title: 'Change Password'),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.xl,
                AppSpacing.lg,
                AppSpacing.xl,
              ),
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  decoration: BoxDecoration(
                    color: AppPalette.of(context).surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppPalette.of(context).borderDefault,
                    ),
                    boxShadow: AppShadows.soft,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.forced
                            ? 'Set a new password to continue'
                            : 'Update your password',
                        style: AppTypography.h4(
                          color: AppPalette.of(context).textInk,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        'Choose a strong password you do not use elsewhere '
                        '(letters and numbers, at least 8 characters).',
                        style: AppTypography.caption(
                          color: AppPalette.of(context).textSecondary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      AuthTextField(
                        label: 'New Password',
                        controller: _newPassword,
                        leadingIcon: Icons.lock_outline,
                        obscureText: _obscureNew,
                        hasError: _passwordError,
                        hintText: 'At least 8 characters',
                        trailing: IconButton(
                          icon: Icon(
                            _obscureNew
                                ? Icons.visibility_off
                                : Icons.visibility,
                            size: 18,
                            color: AppPalette.of(context).textSecondary,
                          ),
                          onPressed: () =>
                              setState(() => _obscureNew = !_obscureNew),
                        ),
                        onChanged: (_) {
                          if (_passwordError) {
                            setState(() => _passwordError = false);
                          }
                        },
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      AuthTextField(
                        label: 'Confirm New Password',
                        controller: _confirmPassword,
                        leadingIcon: Icons.lock_outline,
                        obscureText: _obscureConfirm,
                        hasError: _passwordError,
                        trailing: IconButton(
                          icon: Icon(
                            _obscureConfirm
                                ? Icons.visibility_off
                                : Icons.visibility,
                            size: 18,
                            color: AppPalette.of(context).textSecondary,
                          ),
                          onPressed: () => setState(
                            () => _obscureConfirm = !_obscureConfirm,
                          ),
                        ),
                        onChanged: (_) {
                          if (_passwordError) {
                            setState(() => _passwordError = false);
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              color: AppPalette.of(context).surface,
              border: Border(
                top: BorderSide(color: AppPalette.of(context).borderDefault),
              ),
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: AppButton(
                  label: 'Update Password',
                  variant: AppButtonVariant.brandFilled,
                  isLoading: _saving,
                  onPressed: _saving ? null : _save,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
