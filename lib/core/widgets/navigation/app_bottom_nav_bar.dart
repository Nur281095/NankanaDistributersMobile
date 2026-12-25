import '../../theme/app_colors.dart';
import 'package:nankana_distributers_mobile/core/theme/app_palette.dart';
import 'package:flutter/material.dart';

import '../../theme/app_shadows.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';

class AppBottomNavItem {
  const AppBottomNavItem({
    required this.icon,
    required this.label,
    this.badgeCount,
  });

  final IconData icon;
  final String label;
  final int? badgeCount;
}

/// 5-tab bottom navigation bar with an active pill highlight and an
/// optional badge (used for the cart item count). Includes bottom safe-area
/// padding for the home indicator.
class AppBottomNavBar extends StatelessWidget {
  const AppBottomNavBar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
  });

  final List<AppBottomNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Material(
      color: AppPalette.of(context).pageBackgroundCool,
      elevation: 0,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppPalette.of(context).pageBackgroundCool,
          border: Border(
            top: BorderSide(color: AppPalette.of(context).borderDefault),
          ),
          boxShadow: AppShadows.soft,
        ),
        child: Padding(
          padding: EdgeInsets.only(
            left: AppSpacing.md,
            right: AppSpacing.md,
            top: AppSpacing.sm,
            bottom: AppSpacing.sm + bottomInset,
          ),
          child: SizedBox(
            height: AppSpacing.bottomNavHeight - (AppSpacing.sm * 2),
            child: Row(
              children: [
                for (var i = 0; i < items.length; i++)
                  Expanded(
                    child: _NavTile(
                      item: items[i],
                      active: i == currentIndex,
                      onTap: () => onTap(i),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavTile extends StatelessWidget {
  const _NavTile({
    required this.item,
    required this.active,
    required this.onTap,
  });

  final AppBottomNavItem item;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: active
              ? AppPalette.of(context).radioSelectedBg
              : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.max,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(
                  item.icon,
                  size: 20,
                  color: active
                      ? AppPalette.of(context).brandDark
                      : AppPalette.of(context).textSecondary,
                ),
                if (item.badgeCount != null && item.badgeCount! > 0)
                  Positioned(
                    right: -8,
                    top: -6,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppColors.danger,
                        shape: BoxShape.circle,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(2),
                        child: Text(
                          '${item.badgeCount}',
                          style: AppTypography.caption(color: Colors.white)
                              .copyWith(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                height: 1,
                              ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 3),
            Text(
              item.label,
              style: active
                  ? AppTypography.navLabelActive(
                      color: AppPalette.of(context).brandDark,
                    )
                  : AppTypography.navLabel(
                      color: AppPalette.of(context).textSecondary,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
