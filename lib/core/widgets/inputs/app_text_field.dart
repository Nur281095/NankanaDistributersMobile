import 'package:nankana_distributers_mobile/core/theme/app_palette.dart';
import 'package:flutter/material.dart';

import '../../theme/app_radius.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';

/// A labelled text field matching "Section 2: Form Elements" in the Figma
/// component library. Supports a leading prefix (e.g. "+92"), a leading
/// icon (search), or a trailing icon (password visibility toggle) — the
/// same three variants shown in the reference.
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.label,
    this.controller,
    this.hintText,
    this.prefixText,
    this.leadingIcon,
    this.trailingIcon,
    this.onTrailingIconTap,
    this.obscureText = false,
    this.filled = false,
    this.keyboardType,
    this.onChanged,
  });

  final String label;
  final TextEditingController? controller;
  final String? hintText;
  final String? prefixText;
  final IconData? leadingIcon;
  final IconData? trailingIcon;
  final VoidCallback? onTrailingIconTap;
  final bool obscureText;
  final bool filled;
  final TextInputType? keyboardType;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.bodySemibold(
            color: AppPalette.of(context).textPrimary,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        SizedBox(
          height: AppSpacing.controlHeight,
          child: TextField(
            controller: controller,
            obscureText: obscureText,
            keyboardType: keyboardType,
            onChanged: onChanged,
            style: AppTypography.input(
              color: AppPalette.of(context).textPrimary,
            ),
            decoration: InputDecoration(
              hintText: hintText,
              filled: true,
              fillColor: filled
                  ? AppPalette.of(context).surfaceMuted
                  : AppPalette.of(context).surface,
              prefixText: prefixText != null ? '$prefixText  ' : null,
              prefixStyle: AppTypography.bodyRegular(
                color: AppPalette.of(context).textSecondary,
              ),
              prefixIcon: leadingIcon != null
                  ? Icon(
                      leadingIcon,
                      size: 15,
                      color: AppPalette.of(context).textSecondary,
                    )
                  : null,
              suffixIcon: trailingIcon != null
                  ? IconButton(
                      icon: Icon(
                        trailingIcon,
                        size: 18,
                        color: AppPalette.of(context).textSecondary,
                      ),
                      onPressed: onTrailingIconTap,
                    )
                  : null,
              enabledBorder: OutlineInputBorder(
                borderRadius: AppRadius.smRadius,
                borderSide: BorderSide(
                  color: filled
                      ? Colors.transparent
                      : AppPalette.of(context).borderDefault,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: AppRadius.smRadius,
                borderSide: BorderSide(
                  color: AppPalette.of(context).brandPrimary,
                  width: 1.5,
                ),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: AppRadius.smRadius,
                borderSide: BorderSide(color: AppPalette.of(context).danger),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: AppRadius.smRadius,
                borderSide: BorderSide(
                  color: AppPalette.of(context).danger,
                  width: 1.5,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
