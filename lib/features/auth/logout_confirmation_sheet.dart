import 'package:flutter/material.dart';

import '../../app/app_routes.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/buttons/app_button.dart';

/// Logout Confirmation bottom sheet — Figma `1:501` (sheet portion only).
///
/// The Figma frame composites the Account hub under a dimmed overlay; that
/// hub ships in Phase 7. For Phase 1 we expose the confirmation sheet as a
/// reusable helper any screen can call via [showLogoutConfirmation].
Future<void> showLogoutConfirmation(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: const Color(0x80181C1D),
    builder: (ctx) => const LogoutConfirmationSheet(),
  );
}

class LogoutConfirmationSheet extends StatelessWidget {
  const LogoutConfirmationSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
      decoration: const BoxDecoration(
        color: AppColors.surface,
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
                color: AppColors.borderDefault,
                borderRadius: AppRadius.pillRadius,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: const Color(0x33FFDAD6),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.logout, color: AppColors.danger, size: 22),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Log out?',
              style: AppTypography.h1(color: AppColors.textInk),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'You will need to sign in again to place\norders and view your history.',
              style: AppTypography.input(color: AppColors.textSecondary)
                  .copyWith(height: 24 / 16),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xl),
            AppButton(
              label: 'Log out',
              variant: AppButtonVariant.destructive,
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.of(context).pushNamedAndRemoveUntil(
                  AppRoutes.welcome,
                  (_) => false,
                );
              },
            ),
            const SizedBox(height: AppSpacing.sm),
            AppButton(
              label: 'Cancel',
              variant: AppButtonVariant.secondary,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }
}
