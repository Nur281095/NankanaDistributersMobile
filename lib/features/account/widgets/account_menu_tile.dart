import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';

/// Account hub menu row — Figma Phase 7. A leading icon, an [Expanded]
/// label (so long labels never overflow), an optional unread dot, and a
/// trailing chevron (omitted for terminal actions like Logout).
class AccountMenuTile extends StatelessWidget {
  const AccountMenuTile({
    super.key,
    required this.icon,
    required this.label,
    this.onTap,
    this.showUnreadDot = false,
    this.destructive = false,
    this.showChevron = true,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool showUnreadDot;

  /// Renders [icon] and [label] in [AppColors.danger] and hides the
  /// chevron affordance — used for the Logout row.
  final bool destructive;
  final bool showChevron;

  @override
  Widget build(BuildContext context) {
    final labelColor = destructive
        ? AppPalette.of(context).danger
        : AppPalette.of(context).textInk;
    final iconColor = destructive
        ? AppPalette.of(context).danger
        : AppPalette.of(context).brandDark;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 64),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.sm,
            ),
            child: Row(
              children: [
                Icon(icon, size: 20, color: iconColor),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    label,
                    style: AppTypography.bodySemibold(color: labelColor),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (showUnreadDot) ...[
                  const SizedBox(width: AppSpacing.sm),
                  const _UnreadDot(),
                ],
                if (showChevron) ...[
                  const SizedBox(width: AppSpacing.sm),
                  Icon(
                    Icons.chevron_right,
                    size: 20,
                    color: AppPalette.of(context).textTertiary,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _UnreadDot extends StatelessWidget {
  const _UnreadDot();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 8,
      height: 8,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppPalette.of(context).danger,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}
