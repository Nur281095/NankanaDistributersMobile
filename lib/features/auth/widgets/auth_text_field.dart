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
    this.errorText,
    this.onChanged,
    this.maxLines = 1,
    this.minLines,
    this.maxLength,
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
  final String? errorText;
  final ValueChanged<String>? onChanged;

  /// Number of visible lines. Defaults to 1 (single-line input); pass a
  /// higher value for multi-line fields such as a street address.
  final int maxLines;
  final int? minLines;
  final int? maxLength;

  @override
  Widget build(BuildContext context) {
    final borderColor = hasError
        ? AppPalette.of(context).danger
        : AppPalette.of(context).borderDefault;
    final focusedBorderColor = hasError
        ? AppPalette.of(context).danger
        : AppPalette.of(context).brandPrimary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            style: AppTypography.bodySemibold(
              color: AppPalette.of(context).textInk,
            ),
            children: [
              TextSpan(text: label),
              if (requiredMark)
                TextSpan(
                  text: ' *',
                  style: TextStyle(color: AppPalette.of(context).danger),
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
          maxLines: obscureText ? 1 : maxLines,
          minLines: obscureText ? 1 : minLines,
          maxLength: maxLength,
          onChanged: onChanged,
          style: AppTypography.input(color: AppPalette.of(context).textInk),
          decoration: InputDecoration(
            hintText: hintText,
            errorText: hasError ? errorText : null,
            hintStyle: AppTypography.input(
              color: AppPalette.of(context).textTertiary.withValues(alpha: 0.7),
            ),
            counterText: maxLength == null ? null : '',
            filled: true,
            fillColor: readOnly
                ? AppPalette.of(context).surfaceReadonly
                : AppPalette.of(context).surface,
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: 14,
            ),
            prefixIcon: leadingIcon != null
                ? Icon(
                    leadingIcon,
                    size: 18,
                    color: AppPalette.of(context).textSecondary,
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
        if (helperText != null) ...[
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              Icon(
                Icons.info_outline,
                size: 13,
                color: AppPalette.of(context).textSecondary,
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  helperText!,
                  style: AppTypography.caption(
                    color: AppPalette.of(context).textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
