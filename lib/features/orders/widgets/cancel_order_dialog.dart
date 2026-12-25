import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';
import '../../../core/widgets/buttons/app_button.dart';

/// Centered confirmation dialog for cancelling an order. Resolves to `true`
/// when the user confirms cancellation, `false`/`null` otherwise.
Future<bool?> showCancelOrderDialog(
  BuildContext context, {
  required String orderNumber,
}) {
  return showDialog<bool>(
    context: context,
    barrierDismissible: true,
    builder: (context) => _CancelOrderDialog(orderNumber: orderNumber),
  );
}

class _CancelOrderDialog extends StatelessWidget {
  const _CancelOrderDialog({required this.orderNumber});

  final String orderNumber;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
      child: Container(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl,
          AppSpacing.xl,
          AppSpacing.xl,
          AppSpacing.lg,
        ),
        decoration: BoxDecoration(
          color: AppPalette.of(context).surface,
          borderRadius: BorderRadius.circular(16),
          boxShadow: AppShadows.fab,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: AppPalette.of(context).dangerBgSoft,
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppPalette.of(context).dangerBorderSoft,
                ),
              ),
              child: Icon(
                Icons.warning_amber_rounded,
                size: 32,
                color: AppPalette.of(context).danger,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Cancel order $orderNumber?',
              style: AppTypography.h4(color: AppPalette.of(context).textInk),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Orders can only be cancelled within a limited window after '
              'placement. This action cannot be undone.',
              style: AppTypography.bodyRegular(
                color: AppPalette.of(context).textSecondary,
              ),
              textAlign: TextAlign.center,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: AppSpacing.xl),
            AppButton(
              label: 'Cancel Order',
              variant: AppButtonVariant.destructive,
              onPressed: () => Navigator.of(context).pop(true),
            ),
            const SizedBox(height: AppSpacing.md),
            AppButton(
              label: 'Keep Order',
              variant: AppButtonVariant.secondary,
              onPressed: () => Navigator.of(context).pop(false),
            ),
          ],
        ),
      ),
    );
  }
}
