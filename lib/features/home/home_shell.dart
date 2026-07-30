import 'package:flutter/material.dart';

import '../../app/app_routes.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/buttons/app_button.dart';
import '../../core/widgets/feedback/app_toast.dart';
import '../../core/widgets/navigation/app_bottom_nav_bar.dart';
import '../../core/widgets/navigation/app_top_bar.dart';
import '../../core/widgets/navigation/whatsapp_fab.dart';
import '../auth/logout_confirmation_sheet.dart';
import '../catalog/catalog_tab_screen.dart';
import 'home_screen.dart';
import 'models/home_models.dart';
import 'widgets/home_guest_content.dart';

/// Main app shell after bootstrap/auth — bottom nav + Home / Catalog tabs.
/// Cart / Orders / Account remain lightweight placeholders until later phases.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key, this.isGuest = false});

  final bool isGuest;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final GlobalKey<HomeScreenState> _homeKey = GlobalKey<HomeScreenState>();
  final GlobalKey<CatalogTabScreenState> _catalogKey =
      GlobalKey<CatalogTabScreenState>();
  int _tabIndex = 0;

  static const _navItems = [
    AppBottomNavItem(icon: Icons.home, label: 'Home'),
    AppBottomNavItem(icon: Icons.grid_view, label: 'Catalog'),
    AppBottomNavItem(icon: Icons.shopping_cart_outlined, label: 'Cart', badgeCount: 3),
    AppBottomNavItem(icon: Icons.receipt_long_outlined, label: 'Orders'),
    AppBottomNavItem(icon: Icons.person_outline, label: 'Account'),
  ];

  void _onTab(int index) {
    setState(() => _tabIndex = index);
  }

  void _openCatalog() {
    setState(() => _tabIndex = 1);
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    if (_tabIndex == 1) {
      return _CatalogTopBar(
        topInset: topInset,
        onMenuTap: () {
          if (widget.isGuest) {
            _scaffoldKey.currentState?.openDrawer();
          } else {
            AppToast.warning(
              context,
              title: 'Menu',
              message: 'Account hub lands in Phase 7.',
            );
          }
        },
        onSearchTap: () => Navigator.of(context).pushNamed(AppRoutes.search),
        onNotificationsTap: () => AppToast.warning(
          context,
          title: 'Notifications',
          message: 'Notifications land in Phase 6.',
        ),
      );
    }

    return AppHomeTopBar(
      topInset: topInset,
      showNotificationDot: !widget.isGuest,
      onMenuTap: () {
        if (widget.isGuest) {
          _scaffoldKey.currentState?.openDrawer();
        } else {
          AppToast.warning(
            context,
            title: 'Menu',
            message: 'Account hub lands in Phase 7.',
          );
        }
      },
      onNotificationsTap: () => AppToast.warning(
        context,
        title: 'Notifications',
        message: 'Notifications land in Phase 6.',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: widget.isGuest
          ? AppColors.pageBackgroundCool
          : AppColors.pageBackground,
      drawer: widget.isGuest ? const GuestDrawer() : null,
      appBar: _buildAppBar(context),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      floatingActionButton: _tabIndex == 0 && !widget.isGuest
          ? Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: WhatsAppFab(
                onTap: () => AppToast.success(
                  context,
                  title: 'WhatsApp support',
                  message: 'Opens support chat when settings are wired.',
                ),
              ),
            )
          : null,
      bottomNavigationBar: AppBottomNavBar(
        currentIndex: _tabIndex,
        onTap: _onTab,
        items: widget.isGuest
            ? [
                for (final item in _navItems)
                  AppBottomNavItem(
                    icon: item.icon,
                    label: item.label,
                  ),
              ]
            : _navItems,
      ),
      body: IndexedStack(
        index: _tabIndex,
        children: [
          HomeScreen(
            key: _homeKey,
            isGuest: widget.isGuest,
            onBrowseCatalog: _openCatalog,
          ),
          CatalogTabScreen(key: _catalogKey),
          const _TabPlaceholder(
            title: 'Cart',
            subtitle: 'Phase 4 — Shopping cart screens.',
          ),
          const _TabPlaceholder(
            title: 'Orders',
            subtitle: 'Phase 6 — Order list & detail.',
          ),
          _AccountPlaceholder(
            isGuest: widget.isGuest,
            onPreviewEmptyHome: () {
              setState(() => _tabIndex = 0);
              _homeKey.currentState?.setFeedState(HomeFeedState.empty);
            },
            onPreviewPopulatedHome: () {
              setState(() => _tabIndex = 0);
              _homeKey.currentState?.setFeedState(HomeFeedState.populated);
            },
            onPreviewLoadingHome: () {
              setState(() => _tabIndex = 0);
              _homeKey.currentState?.setFeedState(HomeFeedState.loading);
              Future<void>.delayed(const Duration(milliseconds: 900), () {
                _homeKey.currentState?.setFeedState(HomeFeedState.populated);
              });
            },
            onPreviewCatalogLoading: () {
              setState(() => _tabIndex = 1);
              _catalogKey.currentState?.previewLoading();
            },
            onOpenOfferPlaceholder: () =>
                Navigator.of(context).pushNamed(AppRoutes.offerPlaceholder),
            onOpenSearch: () =>
                Navigator.of(context).pushNamed(AppRoutes.search),
          ),
        ],
      ),
    );
  }
}

/// Catalog-tab top bar: menu · Catalog · search + notifications (Figma `1:1147`).
class _CatalogTopBar extends StatelessWidget implements PreferredSizeWidget {
  const _CatalogTopBar({
    required this.topInset,
    this.onMenuTap,
    this.onSearchTap,
    this.onNotificationsTap,
  });

  final double topInset;
  final VoidCallback? onMenuTap;
  final VoidCallback? onSearchTap;
  final VoidCallback? onNotificationsTap;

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
          SizedBox(height: topInset),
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
                    'Catalog',
                    textAlign: TextAlign.center,
                    style: AppTypography.h1(),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.search, color: AppColors.textPrimary),
                  onPressed: onSearchTap,
                ),
                IconButton(
                  icon: const Icon(
                    Icons.notifications_none,
                    color: AppColors.textPrimary,
                  ),
                  onPressed: onNotificationsTap,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TabPlaceholder extends StatelessWidget {
  const _TabPlaceholder({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(title, style: AppTypography.h3()),
            const SizedBox(height: AppSpacing.sm),
            Text(
              subtitle,
              style: AppTypography.bodyRegular(),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _AccountPlaceholder extends StatelessWidget {
  const _AccountPlaceholder({
    required this.isGuest,
    required this.onPreviewEmptyHome,
    required this.onPreviewPopulatedHome,
    required this.onPreviewLoadingHome,
    required this.onPreviewCatalogLoading,
    required this.onOpenOfferPlaceholder,
    required this.onOpenSearch,
  });

  final bool isGuest;
  final VoidCallback onPreviewEmptyHome;
  final VoidCallback onPreviewPopulatedHome;
  final VoidCallback onPreviewLoadingHome;
  final VoidCallback onPreviewCatalogLoading;
  final VoidCallback onOpenOfferPlaceholder;
  final VoidCallback onOpenSearch;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        Text(
          isGuest ? 'Account (guest)' : 'Account',
          style: AppTypography.h3(),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          isGuest
              ? 'Sign in for orders, addresses, and wholesale pricing. '
                  'Full Account hub lands in Phase 7.'
              : 'Phase 7 will replace this with the real Account hub. '
                  'Use the actions below for Phase 1–3 QA.',
          style: AppTypography.bodyRegular(),
        ),
        const SizedBox(height: AppSpacing.xl),
        if (isGuest) ...[
          AppButton(
            label: 'Sign In',
            variant: AppButtonVariant.brandFilled,
            onPressed: () => Navigator.of(context).pushNamed(AppRoutes.login),
          ),
          const SizedBox(height: AppSpacing.md),
          AppButton(
            label: 'Create account',
            variant: AppButtonVariant.secondary,
            onPressed: () =>
                Navigator.of(context).pushNamed(AppRoutes.register),
          ),
        ] else ...[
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
            onPressed: () =>
                Navigator.of(context).pushNamed(AppRoutes.offline),
          ),
          const SizedBox(height: AppSpacing.xl),
          Text('Home QA', style: AppTypography.bodySemibold()),
          const SizedBox(height: AppSpacing.sm),
          AppButton(
            label: 'Preview Home loading',
            variant: AppButtonVariant.ghost,
            onPressed: onPreviewLoadingHome,
          ),
          const SizedBox(height: AppSpacing.sm),
          AppButton(
            label: 'Preview Home populated',
            variant: AppButtonVariant.ghost,
            onPressed: onPreviewPopulatedHome,
          ),
          const SizedBox(height: AppSpacing.sm),
          AppButton(
            label: 'Preview Home empty',
            variant: AppButtonVariant.ghost,
            onPressed: onPreviewEmptyHome,
          ),
          const SizedBox(height: AppSpacing.xl),
          Text('Catalog QA', style: AppTypography.bodySemibold()),
          const SizedBox(height: AppSpacing.sm),
          AppButton(
            label: 'Preview Catalog loading',
            variant: AppButtonVariant.ghost,
            onPressed: onPreviewCatalogLoading,
          ),
          const SizedBox(height: AppSpacing.sm),
          AppButton(
            label: 'Open Search',
            variant: AppButtonVariant.ghost,
            onPressed: onOpenSearch,
          ),
          const SizedBox(height: AppSpacing.sm),
          AppButton(
            label: 'Open offer placeholder',
            variant: AppButtonVariant.ghost,
            onPressed: onOpenOfferPlaceholder,
          ),
          const SizedBox(height: AppSpacing.md),
          AppButton(
            label: 'Open component library (dev)',
            variant: AppButtonVariant.ghost,
            onPressed: () =>
                Navigator.of(context).pushNamed(AppRoutes.componentLibrary),
          ),
        ],
      ],
    );
  }
}
