import 'package:flutter/material.dart';

import '../../../app/app_routes.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/buttons/app_button.dart';
import '../../../core/widgets/media/app_image.dart';
import '../data/home_mock_data.dart';
import '../models/home_models.dart';

/// Guest home content + side drawer — Figma `1:861`.
class GuestDrawer extends StatelessWidget {
  const GuestDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: AppPalette.of(context).pageBackgroundCool,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: AppPalette.of(context).surfaceMuted,
                    child: Icon(
                      Icons.person_outline,
                      color: AppPalette.of(context).brandPrimary,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Guest User',
                          style: AppTypography.h4(
                            color: AppPalette.of(context).textInk,
                          ),
                        ),
                        Text(
                          'Sign in for full access.',
                          style: AppTypography.caption(
                            color: AppPalette.of(context).textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xxl),
              _DrawerItem(
                icon: Icons.request_quote_outlined,
                label: 'Price List',
                onTap: () => Navigator.pop(context),
              ),
              _DrawerItem(
                icon: Icons.inventory_2_outlined,
                label: 'Stock Updates',
                onTap: () => Navigator.pop(context),
              ),
              _DrawerItem(
                icon: Icons.policy_outlined,
                label: 'Company Policies',
                onTap: () => Navigator.pop(context),
              ),
              _DrawerItem(
                icon: Icons.support_agent_outlined,
                label: 'Support',
                onTap: () {
                  Navigator.pop(context);
                  Navigator.of(context).pushNamed(AppRoutes.support);
                },
              ),
              const Spacer(),
              AppButton(
                label: 'Sign In',
                icon: Icons.login,
                variant: AppButtonVariant.brandFilled,
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.of(context).pushNamed(AppRoutes.login);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  const _DrawerItem({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: AppPalette.of(context).brandDark),
      title: Text(
        label,
        style: AppTypography.bodySemibold(
          color: AppPalette.of(context).textPrimary,
        ),
      ),
      onTap: onTap,
    );
  }
}

/// Welcome CTA card shown above the live CMS feed for guests.
class GuestWelcomeBanner extends StatelessWidget {
  const GuestWelcomeBanner({
    super.key,
    required this.onRegister,
    required this.onSignIn,
  });

  final VoidCallback onRegister;
  final VoidCallback onSignIn;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: AppPalette.of(context).surfaceReadonly,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppPalette.of(context).borderDefault),
        boxShadow: AppShadows.soft,
      ),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: AppPalette.of(context).pageBackgroundCool,
              shape: BoxShape.circle,
              border: Border.all(color: AppPalette.of(context).borderDefault),
            ),
            child: Icon(
              Icons.waving_hand_outlined,
              color: AppPalette.of(context).brandPrimary,
              size: 28,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            'Welcome to Al Basit Traders',
            style: AppTypography.h4(
              color: AppPalette.of(context).textInk,
            ).copyWith(fontSize: 20, height: 28 / 20),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Sign in to unlock wholesale pricing, personalized\n'
            'catalogs, and fast reordering.',
            style: AppTypography.bodyRegular(
              color: AppPalette.of(context).textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 48,
                  child: OutlinedButton(
                    onPressed: onRegister,
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: AppPalette.of(context).brandDark),
                      shape: const StadiumBorder(),
                    ),
                    child: Text(
                      'Register',
                      style: AppTypography.bodySemibold(
                        color: AppPalette.of(context).brandDark,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: SizedBox(
                  height: 48,
                  child: FilledButton(
                    onPressed: onSignIn,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.brandDark,
                      shape: const StadiumBorder(),
                    ),
                    child: Text(
                      'Sign In',
                      style: AppTypography.bodySemibold(color: Colors.white),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Trust / delivery info cards under the guest home feed.
class GuestInfoCards extends StatelessWidget {
  const GuestInfoCards({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        _InfoCard(
          icon: Icons.local_shipping_outlined,
          title: 'Next Day Delivery',
          body:
              'Available for registered wholesale accounts in the metropolitan area.',
        ),
        SizedBox(height: AppSpacing.md),
        _InfoCard(
          icon: Icons.verified_user_outlined,
          title: 'Verified Suppliers',
          body: 'All products sourced directly from authorized manufacturers.',
        ),
      ],
    );
  }
}

/// Legacy standalone guest home (categories + locked MSRP). Kept for previews.
class HomeGuestContent extends StatelessWidget {
  const HomeGuestContent({super.key, this.onBrowseCatalog});

  final VoidCallback? onBrowseCatalog;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        GuestWelcomeBanner(
          onRegister: () => Navigator.of(context).pushNamed(AppRoutes.register),
          onSignIn: () => Navigator.of(context).pushNamed(AppRoutes.login),
        ),
        const SizedBox(height: AppSpacing.xl),
        _CategoryBento(onExplore: onBrowseCatalog),
        const SizedBox(height: AppSpacing.xl),
        const GuestInfoCards(),
      ],
    );
  }
}

class _CategoryBento extends StatelessWidget {
  const _CategoryBento({this.onExplore});

  final VoidCallback? onExplore;

  @override
  Widget build(BuildContext context) {
    final cats = HomeMockData.guestCategories;
    return Column(
      children: [
        Row(
          children: [
            for (var i = 0; i < cats.length; i++) ...[
              if (i > 0) const SizedBox(width: AppSpacing.sm),
              Expanded(child: _CategoryTile(tile: cats[i])),
            ],
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Material(
          color: AppPalette.of(context).surfaceMuted,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            onTap: onExplore,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 28),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppPalette.of(context).borderDefault),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.grid_view,
                    size: 28,
                    color: AppPalette.of(context).textInk,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Explore Full Catalog',
                    style: AppTypography.bodySemibold(
                      color: AppPalette.of(context).textInk,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({required this.tile});

  final HomeCategoryTile tile;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Stack(
          fit: StackFit.expand,
          children: [
            AppImage(
              tile.imageAsset,
              fit: BoxFit.cover,
              placeholder: ColoredBox(
                color: AppPalette.of(context).surfaceMuted,
              ),
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Color(0xCC181C1D)],
                ),
              ),
            ),
            Positioned(
              left: 8,
              right: 8,
              bottom: 8,
              child: Text(
                tile.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.bodySemibold(
                  color: Colors.white,
                ).copyWith(fontSize: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppPalette.of(context).surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppPalette.of(context).borderDefault),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppPalette.of(context).brandPrimary),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTypography.bodySemibold(
                    color: AppPalette.of(context).textInk,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  body,
                  style: AppTypography.bodyRegular(
                    color: AppPalette.of(context).textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
