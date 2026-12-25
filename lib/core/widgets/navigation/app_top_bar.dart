import '../../theme/app_colors.dart';
import 'package:nankana_distributers_mobile/core/theme/app_palette.dart';
import 'package:flutter/material.dart';

import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';

/// Home-style top app bar for main shell tabs: left-aligned title at a fixed
/// inset, optional search, and notifications.
class AppHomeTopBar extends StatelessWidget implements PreferredSizeWidget {
  const AppHomeTopBar({
    super.key,
    this.title = 'Al Basit Traders',
    this.onSearchTap,
    this.onNotificationsTap,
    this.showNotificationDot = false,
    this.notificationCount = 0,
    this.topInset = 0,
  });

  final String title;
  final VoidCallback? onSearchTap;
  final VoidCallback? onNotificationsTap;
  final bool showNotificationDot;
  final int notificationCount;

  /// Status-bar / notch inset from [MediaQuery.paddingOf]. Pass from the
  /// parent so [preferredSize] includes it (PreferredSize has no context).
  final double topInset;

  /// Horizontal inset from the screen edge to the title — shared by every tab.
  static const double titleLeadingInset = AppSpacing.screenPadding;

  /// Total preferred height for the current device safe area.
  static double preferredHeightOf(BuildContext context) =>
      AppSpacing.topBarHeight + MediaQuery.paddingOf(context).top;

  @override
  Size get preferredSize => Size.fromHeight(AppSpacing.topBarHeight + topInset);

  @override
  Widget build(BuildContext context) {
    final inset = topInset > 0 ? topInset : MediaQuery.paddingOf(context).top;

    return Material(
      color: AppPalette.of(context).pageBackgroundCool,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(height: inset),
          Container(
            height: AppSpacing.topBarHeight,
            decoration: BoxDecoration(
              color: AppPalette.of(context).pageBackgroundCool,
              border: Border(
                bottom: BorderSide(color: AppPalette.of(context).borderDefault),
              ),
            ),
            padding: const EdgeInsets.only(
              left: titleLeadingInset,
              right: AppSpacing.sm,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.h1(
                        color: AppPalette.of(context).brandDark,
                      ),
                    ),
                  ),
                ),
                if (onSearchTap != null)
                  IconButton(
                    tooltip: 'Search',
                    icon: Icon(
                      Icons.search,
                      color: AppPalette.of(context).textPrimary,
                    ),
                    onPressed: onSearchTap,
                  ),
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    IconButton(
                      icon: Icon(
                        Icons.notifications_none,
                        color: AppPalette.of(context).textPrimary,
                      ),
                      tooltip: notificationCount > 0
                          ? 'Notifications, $notificationCount unread'
                          : 'Notifications',
                      onPressed: onNotificationsTap,
                    ),
                    if (notificationCount > 0)
                      Positioned(
                        right: 2,
                        top: 2,
                        child: Container(
                          constraints: const BoxConstraints(
                            minWidth: 18,
                            minHeight: 18,
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          decoration: BoxDecoration(
                            color: AppColors.danger,
                            borderRadius: BorderRadius.circular(9),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            notificationCount > 99
                                ? '99+'
                                : '$notificationCount',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      )
                    else if (showNotificationDot)
                      Positioned(
                        right: 10,
                        top: 10,
                        child: CircleAvatar(
                          radius: 4,
                          backgroundColor: AppPalette.of(context).danger,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Back-enabled top app bar (48px) used on every non-root screen: leading
/// back button + left-aligned page title. [AppBar] already respects the
/// top safe area when [primary] is true.
class AppBackTopBar extends StatelessWidget implements PreferredSizeWidget {
  const AppBackTopBar({
    super.key,
    required this.title,
    this.onBack,
    this.actions,
  });

  final String title;
  final VoidCallback? onBack;
  final List<Widget>? actions;

  @override
  Size get preferredSize =>
      const Size.fromHeight(AppSpacing.topBarBackEnabledHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      toolbarHeight: AppSpacing.topBarBackEnabledHeight,
      backgroundColor: AppPalette.of(context).pageBackgroundCool,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      centerTitle: false,
      titleSpacing: 0,
      leading: IconButton(
        iconSize: AppSpacing.backIconSize,
        icon: const Icon(Icons.arrow_back_rounded),
        color: AppPalette.of(context).textPrimary,
        tooltip: MaterialLocalizations.of(context).backButtonTooltip,
        onPressed: onBack ?? () => Navigator.of(context).maybePop(),
      ),
      title: Text(
        title,
        style: AppTypography.h1(color: AppPalette.of(context).brandDark),
      ),
      actions: actions,
    );
  }
}
