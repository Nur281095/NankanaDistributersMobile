import 'package:nankana_distributers_mobile/core/theme/app_palette.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/app_routes.dart';
import '../../core/auth/session_controller.dart';
import '../../core/theme/theme.dart';
import '../../core/utils/support_launcher.dart';
import '../../core/widgets/feedback/app_toast.dart';
import '../../core/widgets/navigation/app_bottom_nav_bar.dart';
import '../../core/widgets/navigation/app_top_bar.dart';
import '../../core/widgets/navigation/whatsapp_fab.dart';
import '../account/account_hub_screen.dart';
import '../cart/cart_controller.dart';
import '../cart/cart_screen.dart';
import '../catalog/catalog_tab_screen.dart';
import '../notifications/data/notifications_providers.dart';
import '../notifications/models/notification_models.dart';
import '../orders/orders_tab_screen.dart';
import 'home_screen.dart';
import 'widgets/home_guest_content.dart';

/// Main app shell after bootstrap/auth — bottom nav + Home / Catalog / Cart /
/// Orders / Account.
class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({super.key, this.isGuest = false, this.initialTabIndex = 0});

  /// Route argument for explicit guest entry. Ignored when a session token
  /// is present (authenticated users always see the signed-in shell).
  final bool isGuest;

  /// Bottom-nav index to open first (0 Home … 3 Orders … 4 Account).
  final int initialTabIndex;

  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final GlobalKey<HomeScreenState> _homeKey = GlobalKey<HomeScreenState>();
  final GlobalKey<CatalogTabScreenState> _catalogKey =
      GlobalKey<CatalogTabScreenState>();
  final GlobalKey<OrdersTabScreenState> _ordersKey =
      GlobalKey<OrdersTabScreenState>();
  late int _tabIndex;
  bool _didRefreshCart = false;
  bool _didRefreshUnread = false;

  @override
  void initState() {
    super.initState();
    _tabIndex = widget.initialTabIndex.clamp(0, 4);
  }

  void _onTab(int index) {
    final previous = _tabIndex;
    setState(() => _tabIndex = index);
    // Reload when opening Orders so newly placed orders appear.
    if (index == 3 && previous != 3) {
      _ordersKey.currentState?.reload();
    }
    // Pull server cart when opening Cart (auth only; guests stay local).
    if (index == 2 && previous != 2 && !_isGuest) {
      CartScope.of(context).refresh();
    }
  }

  void _openCatalog() {
    setState(() => _tabIndex = 1);
  }

  bool get _isGuest {
    final session = ref.watch(sessionControllerProvider);
    if (session.isAuthenticated) return false;
    return widget.isGuest || session.isGuest;
  }

  void _refreshCartIfNeeded(CartController cart) {
    if (_didRefreshCart) return;
    _didRefreshCart = true;
    if (_isGuest) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      cart.refresh();
    });
  }

  void _refreshUnreadIfNeeded() {
    if (_didRefreshUnread) return;
    _didRefreshUnread = true;
    final guest = _isGuest;
    // Never modify providers synchronously during build.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (guest) {
        ref.read(unreadCountProvider.notifier).clear();
        return;
      }
      ref.read(unreadCountProvider.notifier).refresh();
    });
  }

  Future<void> _onNotifications(BuildContext context) async {
    final guest = _isGuest;
    await Navigator.of(context).pushNamed(
      AppRoutes.notifications,
      arguments: {
        'isGuest': guest,
        if (guest) 'viewState': NotificationsViewState.guest.name,
      },
    );
    if (!mounted || guest) return;
    await ref.read(unreadCountProvider.notifier).refresh();
  }

  void _openOrderDetail(String orderId) {
    Navigator.of(
      context,
    ).pushNamed(AppRoutes.orderDetail, arguments: {'orderId': orderId});
  }

  List<AppBottomNavItem> _navItems(int badgeCount) => [
    const AppBottomNavItem(icon: Icons.home, label: 'Home'),
    const AppBottomNavItem(icon: Icons.grid_view, label: 'Catalog'),
    AppBottomNavItem(
      icon: Icons.shopping_cart_outlined,
      label: 'Cart',
      badgeCount: badgeCount > 0 ? badgeCount : null,
    ),
    const AppBottomNavItem(icon: Icons.receipt_long_outlined, label: 'Orders'),
    const AppBottomNavItem(icon: Icons.person_outline, label: 'Account'),
  ];

  PreferredSizeWidget? _buildAppBar(
    BuildContext context, {
    required bool cartEmpty,
    required bool isGuest,
    required int notificationCount,
  }) {
    final topInset = MediaQuery.paddingOf(context).top;
    void openNotifications() {
      // ignore: discarded_futures
      _onNotifications(context);
    }

    if (_tabIndex == 1) {
      return AppHomeTopBar(
        title: 'Catalog',
        topInset: topInset,
        notificationCount: notificationCount,
        onSearchTap: () => Navigator.of(context).pushNamed(AppRoutes.search),
        onNotificationsTap: openNotifications,
      );
    }

    if (_tabIndex == 2 && !cartEmpty) {
      return AppHomeTopBar(
        title: 'Shopping Cart',
        topInset: topInset,
        notificationCount: notificationCount,
        onNotificationsTap: openNotifications,
      );
    }

    if (_tabIndex == 3) {
      return AppHomeTopBar(
        title: 'Orders',
        topInset: topInset,
        notificationCount: notificationCount,
        onNotificationsTap: openNotifications,
      );
    }

    if (_tabIndex == 4) {
      return AppHomeTopBar(
        title: 'Account',
        topInset: topInset,
        notificationCount: notificationCount,
        onNotificationsTap: openNotifications,
      );
    }

    return AppHomeTopBar(
      topInset: topInset,
      notificationCount: notificationCount,
      onSearchTap: _tabIndex == 0
          ? () => Navigator.of(context).pushNamed(AppRoutes.search)
          : null,
      onNotificationsTap: openNotifications,
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart = CartScope.of(context);
    final isGuest = _isGuest;
    final unreadCount = ref.watch(unreadCountProvider);
    final showNotificationDot = !isGuest && unreadCount > 0;
    _refreshCartIfNeeded(cart);
    _refreshUnreadIfNeeded();

    final badge = cart.itemsCount;
    final nav = _navItems(badge);

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppPalette.of(context).pageBackgroundCool,
      drawer: isGuest ? const GuestDrawer() : null,
      appBar: _buildAppBar(
        context,
        cartEmpty: cart.isEmpty,
        isGuest: isGuest,
        notificationCount: isGuest ? 0 : unreadCount,
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      floatingActionButton: _tabIndex == 0 && !isGuest
          ? Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: WhatsAppFab(
                onTap: () async {
                  final ok = await SupportLauncher.whatsapp(
                    SupportLauncher.defaultWhatsapp,
                  );
                  if (!context.mounted || ok) return;
                  AppToast.error(
                    context,
                    title: 'Could not open WhatsApp',
                    message: 'Please install WhatsApp or try Support.',
                  );
                },
              ),
            )
          : null,
      bottomNavigationBar: AppBottomNavBar(
        currentIndex: _tabIndex,
        onTap: _onTab,
        items: isGuest
            ? [
                for (final item in nav)
                  AppBottomNavItem(
                    icon: item.icon,
                    label: item.label,
                    badgeCount: item.label == 'Cart' ? item.badgeCount : null,
                  ),
              ]
            : nav,
      ),
      body: IndexedStack(
        index: _tabIndex,
        children: [
          HomeScreen(
            key: _homeKey,
            isGuest: isGuest,
            onBrowseCatalog: _openCatalog,
            onViewCart: () => _onTab(2),
          ),
          CatalogTabScreen(key: _catalogKey),
          CartScreen(onBrowseCatalog: _openCatalog, isGuest: isGuest),
          OrdersTabScreen(
            key: _ordersKey,
            isGuest: isGuest,
            onBrowseCatalog: _openCatalog,
            onOpenOrder: _openOrderDetail,
          ),
          AccountHubScreen(
            isGuest: isGuest,
            showNotificationDot: showNotificationDot,
          ),
        ],
      ),
    );
  }
}
