import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/app_routes.dart';
import '../../core/network/api_exception.dart';
import '../../core/network/error_presenter.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/buttons/app_button.dart';
import '../../core/widgets/feedback/app_toast.dart';
import 'data/auth_controller.dart';

/// Explicit, user-initiated account deletion required by Google Play.
Future<void> showDeleteAccountConfirmation(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: const Color(0x80181C1D),
    builder: (ctx) => const DeleteAccountConfirmationSheet(),
  );
}

class DeleteAccountConfirmationSheet extends ConsumerStatefulWidget {
  const DeleteAccountConfirmationSheet({super.key});

  @override
  ConsumerState<DeleteAccountConfirmationSheet> createState() =>
      _DeleteAccountConfirmationSheetState();
}

class _DeleteAccountConfirmationSheetState
    extends ConsumerState<DeleteAccountConfirmationSheet> {
  bool _deleting = false;

  Future<void> _deleteAccount() async {
    if (_deleting) return;
    setState(() => _deleting = true);

    try {
      await ref.read(authControllerProvider).deleteAccount();
      if (!mounted) return;
      Navigator.of(context).pop();
      Navigator.of(
        context,
      ).pushNamedAndRemoveUntil(AppRoutes.welcome, (_) => false);
    } on ApiException catch (error) {
      if (!mounted) return;
      AppToast.error(
        context,
        title: 'Could not delete account',
        message: presentApiError(error),
      );
    } finally {
      if (mounted) setState(() => _deleting = false);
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
                Icons.delete_forever_outlined,
                color: AppPalette.of(context).danger,
                size: 24,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Delete your account?',
              style: AppTypography.h1(color: AppPalette.of(context).textInk),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'This permanently removes your profile, saved addresses, cart, '
              'notifications, and sign-in access. Completed order and payment '
              'records are kept only where legally required.',
              style: AppTypography.input(
                color: AppPalette.of(context).textSecondary,
              ).copyWith(height: 24 / 16),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xl),
            AppButton(
              label: 'Delete account',
              variant: AppButtonVariant.destructive,
              isLoading: _deleting,
              onPressed: _deleting ? null : _deleteAccount,
            ),
            const SizedBox(height: AppSpacing.sm),
            AppButton(
              label: 'Keep account',
              variant: AppButtonVariant.secondary,
              onPressed: _deleting ? null : () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }
}
