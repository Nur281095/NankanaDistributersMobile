import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';
import '../../../core/widgets/buttons/app_button.dart';

/// Sticky bottom CTA used across checkout steps.
class CheckoutStickyCta extends StatelessWidget {
  const CheckoutStickyCta({
    super.key,
    required this.label,
    required this.onPressed,
    this.trailingIcon,
    this.variant = AppButtonVariant.primary,
    this.isLoading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? trailingIcon;
  final AppButtonVariant variant;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppPalette.of(context).pageBackgroundCool,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppPalette.of(context).pageBackgroundCool,
          border: Border(
            top: BorderSide(color: AppPalette.of(context).borderDefault),
          ),
          boxShadow: [
            BoxShadow(
              color: Color(0x0D000000),
              blurRadius: 6,
              offset: Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.lg,
            ),
            child: AppButton(
              label: label,
              onPressed: onPressed,
              variant: variant,
              isLoading: isLoading,
              trailingIcon: trailingIcon,
            ),
          ),
        ),
      ),
    );
  }
}
