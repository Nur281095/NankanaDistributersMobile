import 'package:flutter/material.dart';

import '../../app/app_routes.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/buttons/app_button.dart';
import '../../core/widgets/navigation/app_bottom_nav_bar.dart';
import '../../core/widgets/navigation/app_top_bar.dart';
import '../auth/logout_confirmation_sheet.dart';

/// Temporary post-auth landing screen until Phase 2 (Home) lands.
/// Exposes logout / session-expired / offline triggers for Phase 1 QA.
class HomePlaceholderScreen extends StatelessWidget {
  const HomePlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppPalette.of(context).pageBackground,
      appBar: AppHomeTopBar(topInset: MediaQuery.paddingOf(context).top),
      bottomNavigationBar: AppBottomNavBar(
        currentIndex: 0,
        onTap: (_) {},
        items: const [
          AppBottomNavItem(icon: Icons.home, label: 'Home'),
          AppBottomNavItem(icon: Icons.grid_view, label: 'Catalog'),
          AppBottomNavItem(icon: Icons.shopping_cart_outlined, label: 'Cart'),
          AppBottomNavItem(icon: Icons.receipt_long_outlined, label: 'Orders'),
          AppBottomNavItem(icon: Icons.person_outline, label: 'Account'),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Text(
            'Home (placeholder)',
            style: AppTypography.h3(color: AppPalette.of(context).brandDark),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Phase 2 will replace this with the real Home screens. '
            'Use the actions below to review Phase 1 auth edge states.',
            style: AppTypography.bodyRegular(
              color: AppPalette.of(context).textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          AppButton(
            label: 'Log out…',
            variant: AppButtonVariant.destructive,
            onPressed: () => showLogoutConfirmation(context),
          ),
          const SizedBox(height: AppSpacing.md),
          AppButton(
            label: 'Simulate session expired',
            variant: AppButtonVariant.secondary,
            onPressed: () =>
                Navigator.of(context).pushNamed(AppRoutes.sessionExpired),
          ),
          const SizedBox(height: AppSpacing.md),
          AppButton(
            label: 'Simulate offline bootstrap',
            variant: AppButtonVariant.ghost,
            onPressed: () => Navigator.of(context).pushNamed(AppRoutes.offline),
          ),
          const SizedBox(height: AppSpacing.md),
          AppButton(
            label: 'Open component library (dev)',
            variant: AppButtonVariant.ghost,
            onPressed: () =>
                Navigator.of(context).pushNamed(AppRoutes.componentLibrary),
          ),
        ],
      ),
    );
  }
}
