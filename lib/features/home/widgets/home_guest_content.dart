import 'package:flutter/material.dart';

import '../../../app/app_routes.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/buttons/app_button.dart';
import '../../../core/widgets/feedback/app_toast.dart';
import '../data/home_mock_data.dart';
import '../models/home_models.dart';
import 'home_product_card.dart';
import 'home_section_header.dart';
import 'home_sections.dart';

/// Guest home content + side drawer — Figma `1:861`.
class GuestDrawer extends StatelessWidget {
  const GuestDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: AppColors.pageBackgroundCool,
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
                    backgroundColor: AppColors.surfaceMuted,
                    child: Icon(
                      Icons.person_outline,
                      color: AppColors.brandPrimary,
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
                          style: AppTypography.h4(color: AppColors.textInk),
                        ),
                        Text(
                          'Sign in for full access.',
                          style: AppTypography.caption(),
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
                onTap: () => Navigator.pop(context),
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
      leading: Icon(icon, color: AppColors.brandDark),
      title: Text(label, style: AppTypography.bodySemibold()),
      onTap: onTap,
    );
  }
}

class HomeGuestContent extends StatelessWidget {
  const HomeGuestContent({
    super.key,
    this.onBrowseCatalog,
  });

  final VoidCallback? onBrowseCatalog;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        _WelcomeBanner(
          onRegister: () => Navigator.of(context).pushNamed(AppRoutes.register),
          onSignIn: () => Navigator.of(context).pushNamed(AppRoutes.login),
        ),
        const SizedBox(height: AppSpacing.xl),
        HomeSectionHeader(
          title: 'Browse Categories',
          actionLabel: 'View All',
          onAction: onBrowseCatalog,
        ),
        const SizedBox(height: AppSpacing.sm),
        _CategoryBento(onExplore: onBrowseCatalog),
        const SizedBox(height: AppSpacing.xl),
        HomeSectionHeader(
          title: 'Trending Items',
          trailing: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.surfaceMuted,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              'Displaying MSRP',
              style: AppTypography.caption(color: AppColors.textSecondary),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Builder(
          builder: (context) {
            final cardWidth = HomeProductCard.widthForRail(context);
            return SizedBox(
              height: HomeProductRail.railHeightFor(cardWidth),
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: HomeMockData.guestTrending.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(width: AppSpacing.lg),
                itemBuilder: (context, i) {
                  final product = HomeMockData.guestTrending[i];
                  return HomeProductCard(
                    product: product,
                    width: cardWidth,
                    onLockedTap: () => AppToast.warning(
                      context,
                      title: 'Sign in required',
                      message:
                          'Create an account to see wholesale pricing.',
                    ),
                  );
                },
              ),
            );
          },
        ),
        const SizedBox(height: AppSpacing.xl),
        const _InfoCard(
          icon: Icons.local_shipping_outlined,
          title: 'Next Day Delivery',
          body:
              'Available for registered wholesale accounts in the metropolitan area.',
        ),
        const SizedBox(height: AppSpacing.md),
        const _InfoCard(
          icon: Icons.verified_user_outlined,
          title: 'Verified Suppliers',
          body:
              'All products sourced directly from authorized manufacturers.',
        ),
      ],
    );
  }
}

class _WelcomeBanner extends StatelessWidget {
  const _WelcomeBanner({required this.onRegister, required this.onSignIn});

  final VoidCallback onRegister;
  final VoidCallback onSignIn;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: AppColors.surfaceReadonly,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderDefault),
        boxShadow: AppShadows.soft,
      ),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: AppColors.pageBackgroundCool,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.borderDefault),
            ),
            child: const Icon(
              Icons.waving_hand_outlined,
              color: AppColors.brandPrimary,
              size: 28,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            'Welcome to Nankana',
            style: AppTypography.h4(color: AppColors.textInk)
                .copyWith(fontSize: 20, height: 28 / 20),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Sign in to unlock wholesale pricing, personalized\n'
            'catalogs, and fast reordering.',
            style: AppTypography.bodyRegular(),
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
                      side: const BorderSide(color: AppColors.brandDark),
                      shape: const StadiumBorder(),
                    ),
                    child: Text(
                      'Register',
                      style: AppTypography.bodySemibold(
                        color: AppColors.brandDark,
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
          color: AppColors.surfaceMuted,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            onTap: onExplore,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 28),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.borderDefault),
              ),
              child: Column(
                children: [
                  const Icon(Icons.grid_view, size: 28, color: AppColors.textInk),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Explore Full Catalog',
                    style: AppTypography.bodySemibold(color: AppColors.textInk),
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
            Image.asset(
              tile.imageAsset,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) =>
                  const ColoredBox(color: AppColors.surfaceMuted),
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
                style: AppTypography.bodySemibold(color: Colors.white)
                    .copyWith(fontSize: 14),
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
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderDefault),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.brandPrimary),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTypography.bodySemibold(color: AppColors.textInk),
                ),
                const SizedBox(height: 4),
                Text(body, style: AppTypography.bodyRegular()),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
