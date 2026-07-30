import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';

/// Icon-leading text field used across Login / Register / Forgot / Reset.
///
/// Uses a single [TextField] decoration — no outer wrapper — so Material
/// does not paint a second filled layer over the border (the "white overlay"
/// glitch seen in earlier builds).
class AuthTextField extends StatelessWidget {
  const AuthTextField({
    super.key,
    required this.label,
    this.controller,
    this.hintText,
    this.leadingIcon,
    this.trailing,
    this.obscureText = false,
    this.requiredMark = false,
    this.hasError = false,
    this.readOnly = false,
    this.keyboardType,
    this.helperText,
    this.onChanged,
  });

  final String label;
  final TextEditingController? controller;
  final String? hintText;
  final IconData? leadingIcon;
  final Widget? trailing;
  final bool obscureText;
  final bool requiredMark;
  final bool hasError;
  final bool readOnly;
  final TextInputType? keyboardType;
  final String? helperText;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    final borderColor =
        hasError ? AppColors.danger : AppColors.borderDefault;
    final focusedBorderColor =
        hasError ? AppColors.danger : AppColors.brandPrimary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            style: AppTypography.bodySemibold(color: AppColors.textInk),
            children: [
              TextSpan(text: label),
              if (requiredMark)
                const TextSpan(
                  text: ' *',
                  style: TextStyle(color: AppColors.danger),
                ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        TextField(
          controller: controller,
          obscureText: obscureText,
          readOnly: readOnly,
          enabled: !readOnly,
          keyboardType: keyboardType,
          onChanged: onChanged,
          style: AppTypography.input(color: AppColors.textInk),
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: AppTypography.input(
              color: AppColors.textTertiary.withValues(alpha: 0.7),
            ),
            filled: true,
            fillColor:
                readOnly ? AppColors.surfaceReadonly : AppColors.surface,
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: 14,
            ),
            prefixIcon: leadingIcon != null
                ? Icon(
                    leadingIcon,
                    size: 18,
                    color: AppColors.textSecondary,
                  )
                : null,
            prefixIconConstraints: const BoxConstraints(minWidth: 44),
            suffixIcon: trailing,
            suffixIconConstraints: const BoxConstraints(minWidth: 44),
            enabledBorder: OutlineInputBorder(
              borderRadius: AppRadius.smRadius,
              borderSide: BorderSide(color: borderColor),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: AppRadius.smRadius,
              borderSide: BorderSide(
                color: focusedBorderColor,
                width: hasError ? 1 : 1.5,
              ),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: AppRadius.smRadius,
              borderSide: BorderSide(color: borderColor),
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
        if (helperText != null) ...[
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              const Icon(
                Icons.info_outline,
                size: 13,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(helperText!, style: AppTypography.caption()),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
