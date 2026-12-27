import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/app_routes.dart';
import '../../core/auth/session_controller.dart';
import '../../core/models/user.dart';
import '../../core/settings/app_settings_controller.dart';
import '../../core/theme/appearance_controller.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/buttons/app_button.dart';
import '../../core/widgets/feedback/app_toast.dart';
import '../auth/delete_account_confirmation_sheet.dart';
import '../auth/logout_confirmation_sheet.dart';
import '../loyalty/providers.dart';
import '../notifications/data/notifications_providers.dart';
import 'models/account_models.dart';
import 'widgets/account_menu_tile.dart';
import 'widgets/profile_avatar.dart';

/// Account hub — Figma Phase 7. Rendered as a HomeShell tab body: no
/// Scaffold/AppBar here, the shell supplies those.
class AccountHubScreen extends StatelessWidget {
  const AccountHubScreen({
    super.key,
    this.isGuest = false,
    this.showNotificationDot = true,
  });

  final bool isGuest;

  /// Red dot on the Notifications row — only meaningful when signed in.
  final bool showNotificationDot;

  @override
  Widget build(BuildContext context) {
    if (isGuest) {
      return const _GuestAccountBody();
    }
    return _AuthAccountBody(showNotificationDot: showNotificationDot);
  }
}

class _AuthAccountBody extends ConsumerWidget {
  const _AuthAccountBody({required this.showNotificationDot});

  final bool showNotificationDot;

  Future<void> _openNotifications(WidgetRef ref, BuildContext context) async {
    await Navigator.of(
      context,
    ).pushNamed(AppRoutes.notifications, arguments: {'isGuest': false});
    await ref.read(unreadCountProvider.notifier).refresh();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(sessionControllerProvider).user;
    final loyalty = ref.watch(loyaltyProvider).value;
    final showRewards =
        loyalty != null && (loyalty.isActive || loyalty.needsVerification);
    final profile = user != null
        ? AccountProfile.fromUser(user)
        : const AccountProfile(fullName: 'Your account', phone: '', email: '');

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.xxl,
      ),
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: AppPalette.of(context).surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppPalette.of(context).borderDefault),
            boxShadow: AppShadows.soft,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              ProfileAvatar(
                initials: profile.initials,
                size: 64,
                textStyle: AppTypography.h3(
                  color: AppColors.textOnOrange,
                ).copyWith(fontSize: 22, height: 26 / 22),
              ),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      profile.fullName,
                      style: AppTypography.h4(
                        color: AppPalette.of(context).textInk,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      profile.phone,
                      style: AppTypography.bodyRegular(
                        color: AppPalette.of(context).textSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      profile.email,
                      style: AppTypography.bodyRegular(
                        color: AppPalette.of(context).textSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        DecoratedBox(
          decoration: BoxDecoration(
            color: AppPalette.of(context).surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppPalette.of(context).borderDefault),
            boxShadow: AppShadows.soft,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Column(
              children: [
                AccountMenuTile(
                  icon: Icons.person_outline,
                  label: 'Edit Profile',
                  onTap: () async {
                    await Navigator.of(
                      context,
                    ).pushNamed(AppRoutes.editProfile);
                    // Session user is already updated by Edit Profile save.
                  },
                ),
                Divider(height: 1, color: AppPalette.of(context).borderLight),
                if (user != null &&
                    ref.watch(appSettingsProvider)?.phoneVerificationRequired ==
                        true) ...[
                  AccountMenuTile(
                    icon: user.phoneVerified
                        ? Icons.verified_outlined
                        : Icons.phonelink_lock_outlined,
                    label: user.phoneVerified ? 'Verified' : 'Verify phone',
                    onTap: () => Navigator.of(
                      context,
                    ).pushNamed(AppRoutes.phoneVerification),
                  ),
                  Divider(height: 1, color: AppPalette.of(context).borderLight),
                ],
                AccountMenuTile(
                  icon: Icons.storefront_outlined,
                  label: _shopRowLabel(user),
                  onTap: () => Navigator.of(
                    context,
                  ).pushNamed(AppRoutes.shopVerification),
                ),
                Divider(height: 1, color: AppPalette.of(context).borderLight),
                if (showRewards) ...[
                  AccountMenuTile(
                    icon: Icons.card_giftcard_outlined,
                    label: 'Rewards',
                    onTap: () =>
                        Navigator.of(context).pushNamed(AppRoutes.rewards),
                  ),
                  Divider(height: 1, color: AppPalette.of(context).borderLight),
                ],
                AccountMenuTile(
                  icon: Icons.lock_outline,
                  label: 'Change Password',
                  onTap: () =>
                      Navigator.of(context).pushNamed(AppRoutes.changePassword),
                ),
                Divider(height: 1, color: AppPalette.of(context).borderLight),
                AccountMenuTile(
                  icon: Icons.location_on_outlined,
                  label: 'Addresses',
                  onTap: () =>
                      Navigator.of(context).pushNamed(AppRoutes.addresses),
                ),
                Divider(height: 1, color: AppPalette.of(context).borderLight),
                if (user?.isCustomer == true) ...[
                  AccountMenuTile(
                    icon: Icons.my_location,
                    label: 'My delivery location',
                    onTap: () => Navigator.of(
                      context,
                    ).pushNamed(AppRoutes.deliveryLocation),
                  ),
                  Divider(height: 1, color: AppPalette.of(context).borderLight),
                ],
                AccountMenuTile(
                  icon: Icons.notifications_none,
                  label: 'Notifications',
                  showUnreadDot: showNotificationDot,
                  onTap: () {
                    // ignore: discarded_futures
                    _openNotifications(ref, context);
                  },
                ),
                Divider(height: 1, color: AppPalette.of(context).borderLight),
                AccountMenuTile(
                  icon: Icons.notifications_active_outlined,
                  label: 'Notification Preferences',
                  onTap: () => Navigator.of(
                    context,
                  ).pushNamed(AppRoutes.notificationPreferences),
                ),
                Divider(height: 1, color: AppPalette.of(context).borderLight),
                const _AppearanceTile(),
                Divider(height: 1, color: AppPalette.of(context).borderLight),
                AccountMenuTile(
                  icon: Icons.help_outline,
                  label: 'Support',
                  onTap: () =>
                      Navigator.of(context).pushNamed(AppRoutes.support),
                ),
                Divider(height: 1, color: AppPalette.of(context).borderLight),
                AccountMenuTile(
                  icon: Icons.delete_outline,
                  label: 'Delete Account',
                  destructive: true,
                  showChevron: false,
                  onTap: () => showDeleteAccountConfirmation(context),
                ),
                Divider(height: 1, color: AppPalette.of(context).borderLight),
                AccountMenuTile(
                  icon: Icons.logout,
                  label: 'Logout',
                  destructive: true,
                  showChevron: false,
                  onTap: () => showLogoutConfirmation(context),
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: AppSpacing.xl),
          child: Center(
            child: Text(
              'v1.1.0',
              style: AppTypography.caption(
                color: AppPalette.of(context).textSecondary,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Customers apply to become a shop; shops see their verification status.
String _shopRowLabel(User? user) {
  final status = user?.shopVerificationStatus;
  if (user?.isCustomer != true) {
    return 'Shop Verification · ${_shopStatusLabel(status)}';
  }
  return status == null || status == 'unverified'
      ? 'Apply as a shop'
      : 'Apply as a shop · ${_shopStatusLabel(status)}';
}

String _shopStatusLabel(String? status) => switch (status) {
  'pending' => 'Pending',
  'verified' => 'Verified',
  'rejected' => 'Rejected',
  'revoked' => 'Revoked',
  _ => 'Unverified',
};

class _GuestAccountBody extends StatelessWidget {
  const _GuestAccountBody();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.xl,
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Column(
              children: [
                Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    color: AppPalette.of(context).surfaceMuted,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.person_off_outlined,
                    size: 40,
                    color: AppPalette.of(context).textTertiary,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  "You're browsing as a guest",
                  style: AppTypography.h4(
                    color: AppPalette.of(context).textInk,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Sign in or create an account to order, save addresses, '
                  'and track your orders.',
                  style: AppTypography.bodyRegular(
                    color: AppPalette.of(context).textSecondary,
                  ),
                  textAlign: TextAlign.center,
                  softWrap: true,
                ),
                const SizedBox(height: AppSpacing.xl),
                AppButton(
                  label: 'Log In',
                  icon: Icons.login,
                  variant: AppButtonVariant.brandFilled,
                  onPressed: () =>
                      Navigator.of(context).pushNamed(AppRoutes.login),
                ),
                const SizedBox(height: AppSpacing.md),
                AppButton(
                  label: 'Create Account',
                  variant: AppButtonVariant.primaryPill,
                  onPressed: () =>
                      Navigator.of(context).pushNamed(AppRoutes.register),
                ),
                const SizedBox(height: AppSpacing.xl),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppPalette.of(context).surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppPalette.of(context).borderDefault,
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Column(
                      children: [
                        const _AppearanceTile(),
                        Divider(
                          height: 1,
                          color: AppPalette.of(context).borderLight,
                        ),
                        AccountMenuTile(
                          icon: Icons.support_agent_outlined,
                          label: 'Contact Support',
                          onTap: () => Navigator.of(
                            context,
                          ).pushNamed(AppRoutes.support),
                        ),
                        Divider(
                          height: 1,
                          color: AppPalette.of(context).borderLight,
                        ),
                        AccountMenuTile(
                          icon: Icons.info_outline,
                          label: 'About',
                          onTap: () => AppToast.warning(
                            context,
                            title: 'About Al Basit Traders',
                            message:
                                'Wholesale ordering, made simple. '
                                'Version 1.1.',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _AppearanceTile extends ConsumerWidget {
  const _AppearanceTile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(appearanceProvider);
    return AccountMenuTile(
      icon: Icons.brightness_6_outlined,
      label: 'Appearance · ${mode == ThemeMode.dark ? 'Dark' : 'Light'}',
      onTap: () => showModalBottomSheet<void>(
        context: context,
        builder: (sheetContext) => SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: Text(
                  'Appearance',
                  style: Theme.of(sheetContext).textTheme.titleLarge,
                ),
              ),
              for (final option in [ThemeMode.light, ThemeMode.dark])
                ListTile(
                  title: Text(option == ThemeMode.light ? 'Light' : 'Dark'),
                  leading: Icon(
                    option == ThemeMode.light
                        ? Icons.light_mode_outlined
                        : Icons.dark_mode_outlined,
                  ),
                  trailing: mode == option ? const Icon(Icons.check) : null,
                  selected: mode == option,
                  onTap: () {
                    ref.read(appearanceProvider.notifier).select(option);
                    Navigator.of(sheetContext).pop();
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}
