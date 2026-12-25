import 'package:nankana_distributers_mobile/core/theme/app_palette.dart';
import 'package:flutter/material.dart';

import '../../theme/app_radius.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';

/// Selectable tile used for payment-method-style single choice lists
/// ("Radio Tiles" in Section 2 of the component library).
class AppRadioTile extends StatelessWidget {
  const AppRadioTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: AppRadius.smRadius,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: selected
              ? AppPalette.of(context).radioSelectedBg
              : AppPalette.of(context).surface,
          borderRadius: AppRadius.smRadius,
          border: Border.all(
            color: selected
                ? AppPalette.of(context).brandPrimary
                : AppPalette.of(context).borderDefault,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, size: 20, color: AppPalette.of(context).textSecondary),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTypography.bodySemibold(
                      color: AppPalette.of(context).textPrimary,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: AppTypography.caption(
                      color: AppPalette.of(context).textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Icon(
              selected ? Icons.radio_button_checked : Icons.radio_button_off,
              size: 20,
              color: selected
                  ? AppPalette.of(context).brandPrimary
                  : AppPalette.of(context).borderDefault,
            ),
          ],
        ),
      ),
    );
  }
}
