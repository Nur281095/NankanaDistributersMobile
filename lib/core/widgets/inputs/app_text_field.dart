import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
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
        Text(label, style: AppTypography.bodySemibold()),
        const SizedBox(height: AppSpacing.xs),
        SizedBox(
          height: AppSpacing.controlHeight,
          child: TextField(
            controller: controller,
            obscureText: obscureText,
            keyboardType: keyboardType,
            onChanged: onChanged,
            style: AppTypography.input(),
            decoration: InputDecoration(
              hintText: hintText,
              filled: true,
              fillColor: filled ? AppColors.surfaceMuted : AppColors.surface,
              prefixText: prefixText != null ? '$prefixText  ' : null,
              prefixStyle:
                  AppTypography.bodyRegular(color: AppColors.textSecondary),
              prefixIcon: leadingIcon != null
                  ? Icon(leadingIcon, size: 15, color: AppColors.textSecondary)
                  : null,
              suffixIcon: trailingIcon != null
                  ? IconButton(
                      icon: Icon(
                        trailingIcon,
                        size: 18,
                        color: AppColors.textSecondary,
                      ),
                      onPressed: onTrailingIconTap,
                    )
                  : null,
              enabledBorder: OutlineInputBorder(
                borderRadius: AppRadius.smRadius,
                borderSide: BorderSide(
                  color: filled ? Colors.transparent : AppColors.borderDefault,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: AppRadius.smRadius,
                borderSide: const BorderSide(
                  color: AppColors.brandPrimary,
                  width: 1.5,
                ),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: AppRadius.smRadius,
                borderSide: const BorderSide(color: AppColors.danger),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: AppRadius.smRadius,
                borderSide: const BorderSide(color: AppColors.danger, width: 1.5),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
