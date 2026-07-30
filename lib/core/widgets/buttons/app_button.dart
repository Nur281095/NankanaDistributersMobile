import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_radius.dart';
import '../../theme/app_shadows.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';

/// Button visual style.
///
/// Phase 0 library: [primary], [secondary], [ghost], [destructive].
/// Phase 1 auth: [brandFilled] (dark teal fill, white text — Forgot/Reset/
/// Session Expired), [primaryPill]/[secondaryPill]/[ghostPill] for Welcome
/// & Offline screens that use fully-rounded CTAs.
enum AppButtonVariant {
  primary,
  secondary,
  ghost,
  destructive,
  brandFilled,
  primaryPill,
  secondaryPill,
  ghostPill,
}

/// A full-width, 48px-tall button matching the design system. Handles the
/// default / loading / disabled states shown in Figma via [isLoading] and
/// [onPressed] (pass `null` to disable).
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.isLoading = false,
    this.icon,
    this.trailingIcon,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final bool isLoading;
  final IconData? icon;
  final IconData? trailingIcon;

  bool get _isDisabled => onPressed == null && !isLoading;

  bool get _isPill =>
      variant == AppButtonVariant.primaryPill ||
      variant == AppButtonVariant.secondaryPill ||
      variant == AppButtonVariant.ghostPill;

  BorderRadius get _radius =>
      _isPill ? AppRadius.pillRadius : AppRadius.xsRadius;

  @override
  Widget build(BuildContext context) {
    final _ButtonStyleSpec spec = _resolveSpec();

    return Opacity(
      opacity: _isDisabled ? 0.6 : (isLoading ? 0.9 : 1),
      child: SizedBox(
        height: AppSpacing.controlHeight,
        width: double.infinity,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: spec.background,
            borderRadius: _radius,
            border: spec.border,
            boxShadow: spec.showShadow ? AppShadows.soft : null,
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: _radius,
              onTap: _isDisabled || isLoading ? null : onPressed,
              child: Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isLoading)
                      SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: spec.foreground,
                        ),
                      )
                    else if (icon != null)
                      Icon(icon, size: 16, color: spec.foreground),
                    if (isLoading || icon != null)
                      const SizedBox(width: AppSpacing.xs),
                    Text(
                      isLoading ? 'Processing...' : label,
                      style: AppTypography.bodySemibold(color: spec.foreground),
                    ),
                    if (!isLoading && trailingIcon != null) ...[
                      const SizedBox(width: AppSpacing.xs),
                      Icon(trailingIcon, size: 14, color: spec.foreground),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  _ButtonStyleSpec _resolveSpec() {
    if (_isDisabled &&
        (variant == AppButtonVariant.primary ||
            variant == AppButtonVariant.primaryPill)) {
      return const _ButtonStyleSpec(
        background: AppColors.disabledBg,
        foreground: AppColors.textSecondary,
      );
    }

    switch (variant) {
      case AppButtonVariant.primary:
      case AppButtonVariant.primaryPill:
        return const _ButtonStyleSpec(
          background: AppColors.accentOrange,
          foreground: AppColors.textOnOrange,
          showShadow: true,
        );
      case AppButtonVariant.secondary:
      case AppButtonVariant.secondaryPill:
        return const _ButtonStyleSpec(
          background: AppColors.surface,
          foreground: AppColors.brandDark,
          border: Border.fromBorderSide(
            BorderSide(color: AppColors.brandDark),
          ),
        );
      case AppButtonVariant.ghost:
      case AppButtonVariant.ghostPill:
        return const _ButtonStyleSpec(
          background: Colors.transparent,
          foreground: AppColors.brandDark,
        );
      case AppButtonVariant.destructive:
        return const _ButtonStyleSpec(
          background: AppColors.danger,
          foreground: Colors.white,
        );
      case AppButtonVariant.brandFilled:
        return const _ButtonStyleSpec(
          background: AppColors.brandDark,
          foreground: Colors.white,
          showShadow: true,
        );
    }
  }
}

class _ButtonStyleSpec {
  const _ButtonStyleSpec({
    required this.background,
    required this.foreground,
    this.border,
    this.showShadow = false,
  });

  final Color background;
  final Color foreground;
  final BoxBorder? border;
  final bool showShadow;
}
