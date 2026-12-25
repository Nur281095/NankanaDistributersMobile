import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_palette.dart';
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
    this.borderRadius,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final bool isLoading;
  final IconData? icon;
  final IconData? trailingIcon;
  final BorderRadius? borderRadius;

  bool get _isDisabled => onPressed == null && !isLoading;

  bool get _isPill =>
      variant == AppButtonVariant.primaryPill ||
      variant == AppButtonVariant.secondaryPill ||
      variant == AppButtonVariant.ghostPill;

  BorderRadius get _radius =>
      borderRadius ?? (_isPill ? AppRadius.pillRadius : AppRadius.xsRadius);

  @override
  Widget build(BuildContext context) {
    final _ButtonStyleSpec spec = _resolveSpec(context);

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
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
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
                      Flexible(
                        child: Text(
                          isLoading ? 'Processing...' : label,
                          style: AppTypography.bodySemibold(
                            color: spec.foreground,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                        ),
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
      ),
    );
  }

  _ButtonStyleSpec _resolveSpec(BuildContext context) {
    if (_isDisabled &&
        (variant == AppButtonVariant.primary ||
            variant == AppButtonVariant.primaryPill)) {
      return _ButtonStyleSpec(
        background: AppPalette.of(context).disabledBg,
        foreground: AppPalette.of(context).textSecondary,
      );
    }

    switch (variant) {
      case AppButtonVariant.primary:
      case AppButtonVariant.primaryPill:
        return _ButtonStyleSpec(
          background: AppColors.accentOrange,
          foreground: AppColors.textOnOrange,
          showShadow: true,
        );
      case AppButtonVariant.secondary:
      case AppButtonVariant.secondaryPill:
        return _ButtonStyleSpec(
          background: AppPalette.of(context).surface,
          foreground: AppPalette.of(context).brandDark,
          border: Border.fromBorderSide(
            BorderSide(color: AppPalette.of(context).brandDark),
          ),
        );
      case AppButtonVariant.ghost:
      case AppButtonVariant.ghostPill:
        return _ButtonStyleSpec(
          background: Colors.transparent,
          foreground: AppPalette.of(context).brandDark,
        );
      case AppButtonVariant.destructive:
        return _ButtonStyleSpec(
          background: AppColors.danger,
          foreground: Colors.white,
        );
      case AppButtonVariant.brandFilled:
        return _ButtonStyleSpec(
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
