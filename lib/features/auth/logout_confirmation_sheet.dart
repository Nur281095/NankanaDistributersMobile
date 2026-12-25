import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/app_routes.dart';
import '../../core/network/api_exception.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/buttons/app_button.dart';
import 'data/auth_controller.dart';

/// Logout Confirmation bottom sheet — Figma `1:501` (sheet portion only).
Future<void> showLogoutConfirmation(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: const Color(0x80181C1D),
    builder: (ctx) => const LogoutConfirmationSheet(),
  );
}

class LogoutConfirmationSheet extends ConsumerStatefulWidget {
  const LogoutConfirmationSheet({super.key});

  @override
  ConsumerState<LogoutConfirmationSheet> createState() =>
      _LogoutConfirmationSheetState();
}

class _LogoutConfirmationSheetState
    extends ConsumerState<LogoutConfirmationSheet> {
  bool _loggingOut = false;

  Future<void> _logout() async {
    if (_loggingOut) return;
    setState(() => _loggingOut = true);
    try {
      await ref.read(authControllerProvider).logout();
      if (!mounted) return;
      Navigator.of(context).pop();
      Navigator.of(
        context,
      ).pushNamedAndRemoveUntil(AppRoutes.welcome, (_) => false);
    } on ApiException {
      // Local session is cleared in AuthController.finally; still leave.
      if (!mounted) return;
      Navigator.of(context).pop();
      Navigator.of(
        context,
      ).pushNamedAndRemoveUntil(AppRoutes.welcome, (_) => false);
    } finally {
      if (mounted) setState(() => _loggingOut = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
      decoration: BoxDecoration(
        color: AppPalette.of(context).surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 32,
              height: 4,
              decoration: BoxDecoration(
                color: AppPalette.of(context).borderDefault,
                borderRadius: AppRadius.pillRadius,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Container(
              width: 48,
              height: 48,
              decoration: const BoxDecoration(
                color: Color(0x33FFDAD6),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.logout,
                color: AppPalette.of(context).danger,
                size: 22,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Log out?',
              style: AppTypography.h1(color: AppPalette.of(context).textInk),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'You will need to sign in again to place orders and view your history.',
              style: AppTypography.input(
                color: AppPalette.of(context).textSecondary,
              ).copyWith(height: 24 / 16),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xl),
            AppButton(
              label: 'Log out',
              variant: AppButtonVariant.destructive,
              isLoading: _loggingOut,
              onPressed: _loggingOut ? null : _logout,
            ),
            const SizedBox(height: AppSpacing.sm),
            AppButton(
              label: 'Cancel',
              variant: AppButtonVariant.secondary,
              onPressed: _loggingOut ? null : () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }
}
