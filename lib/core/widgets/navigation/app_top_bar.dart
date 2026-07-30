import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';

/// Home-style top app bar: 64px content + status-bar safe inset,
/// centered brand title, leading menu, trailing notifications.
class AppHomeTopBar extends StatelessWidget implements PreferredSizeWidget {
  const AppHomeTopBar({
    super.key,
    this.title = 'Nankana Distributors',
    this.onMenuTap,
    this.onNotificationsTap,
    this.showNotificationDot = false,
    this.topInset = 0,
  });

  final String title;
  final VoidCallback? onMenuTap;
  final VoidCallback? onNotificationsTap;
  final bool showNotificationDot;

  /// Status-bar / notch inset from [MediaQuery.paddingOf]. Pass from the
  /// parent so [preferredSize] includes it (PreferredSize has no context).
  final double topInset;

  /// Total preferred height for the current device safe area.
  static double preferredHeightOf(BuildContext context) =>
      AppSpacing.topBarHeight + MediaQuery.paddingOf(context).top;

  @override
  Size get preferredSize =>
      Size.fromHeight(AppSpacing.topBarHeight + topInset);

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.pageBackgroundCool,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(height: topInset > 0 ? topInset : MediaQuery.paddingOf(context).top),
          Container(
            height: AppSpacing.topBarHeight,
            decoration: const BoxDecoration(
              color: AppColors.pageBackgroundCool,
              border: Border(bottom: BorderSide(color: AppColors.borderDefault)),
            ),
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.menu, color: AppColors.textPrimary),
                  onPressed: onMenuTap,
                ),
                Expanded(
                  child: Text(
                    title,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.h1(),
                  ),
                ),
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    IconButton(
                      icon: const Icon(
                        Icons.notifications_none,
                        color: AppColors.textPrimary,
                      ),
                      onPressed: onNotificationsTap,
                    ),
                    if (showNotificationDot)
                      const Positioned(
                        right: 10,
                        top: 10,
                        child: CircleAvatar(
                          radius: 4,
                          backgroundColor: AppColors.danger,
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
  const AppBackTopBar({super.key, required this.title, this.onBack, this.actions});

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
      centerTitle: false,
      titleSpacing: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, size: 16),
        onPressed: onBack ?? () => Navigator.of(context).maybePop(),
      ),
      title: Text(title, style: AppTypography.h1()),
      actions: actions,
    );
  }
}
