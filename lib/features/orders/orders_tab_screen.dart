import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/app_routes.dart';
import '../../core/network/error_presenter.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/buttons/app_button.dart';
import 'data/orders_providers.dart';
import 'models/order_models.dart';
import 'widgets/order_list_card.dart';

/// Orders tab root — segmented Current/Delivered/Cancelled lists.
class OrdersTabScreen extends ConsumerStatefulWidget {
  const OrdersTabScreen({
    super.key,
    this.isGuest = false,
    this.onBrowseCatalog,
    this.onOpenOrder,
  });

  final bool isGuest;
  final VoidCallback? onBrowseCatalog;
  final ValueChanged<String>? onOpenOrder;

  @override
  ConsumerState<OrdersTabScreen> createState() => OrdersTabScreenState();
}

class OrdersTabScreenState extends ConsumerState<OrdersTabScreen> {
  OrderListTab _tab = OrderListTab.current;
  final List<OrderSummary> _orders = [];
  bool _loading = true;
  bool _loadingMore = false;
  String? _error;
  int _page = 1;
  bool _hasMore = true;

  /// Used by Account-tab QA actions to jump straight to a tab.
  void setTab(OrderListTab tab) {
    if (!mounted || tab == _tab) return;
    setState(() => _tab = tab);
    // ignore: discarded_futures
    _loadInitial();
  }

  /// Re-fetch the active segment (e.g. after placing an order).
  void reload() {
    if (!mounted || widget.isGuest) return;
    // ignore: discarded_futures
    _loadInitial();
  }

  @override
  void initState() {
    super.initState();
    if (!widget.isGuest) {
      // ignore: discarded_futures
      _loadInitial();
    }
  }

  @override
  void didUpdateWidget(covariant OrdersTabScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isGuest && !widget.isGuest) {
      // ignore: discarded_futures
      _loadInitial();
    }
  }

  Future<void> _loadInitial() async {
    if (widget.isGuest) return;
    setState(() {
      _loading = true;
      _error = null;
      _page = 1;
      _hasMore = true;
    });

    try {
      final page = await ref
          .read(ordersApiProvider)
          .listOrders(tab: _tab, page: 1);
      if (!mounted) return;
      setState(() {
        _orders
          ..clear()
          ..addAll(page.items);
        _hasMore = page.hasMorePages;
        _page = page.meta.currentPage;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = presentApiError(error);
        _orders.clear();
      });
    }
  }

  Future<void> _loadMore() async {
    if (widget.isGuest ||
        _loadingMore ||
        _loading ||
        !_hasMore ||
        _error != null) {
      return;
    }
    setState(() => _loadingMore = true);

    try {
      final nextPage = _page + 1;
      final page = await ref
          .read(ordersApiProvider)
          .listOrders(tab: _tab, page: nextPage);
      if (!mounted) return;
      setState(() {
        _orders.addAll(page.items);
        _hasMore = page.hasMorePages;
        _page = page.meta.currentPage;
        _loadingMore = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loadingMore = false);
    }
  }

  void _selectTab(OrderListTab tab) {
    if (tab == _tab) return;
    setState(() => _tab = tab);
    // ignore: discarded_futures
    _loadInitial();
  }

  void _openOrder(OrderSummary order) {
    if (widget.onOpenOrder != null) {
      widget.onOpenOrder!(order.id);
      return;
    }
    Navigator.of(
      context,
    ).pushNamed(AppRoutes.orderDetail, arguments: {'orderId': order.id});
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isGuest) {
      return _GuestOrdersPrompt(onBrowseCatalog: widget.onBrowseCatalog);
    }

    return RefreshIndicator(
      color: AppPalette.of(context).brandPrimary,
      onRefresh: _loadInitial,
      child: NotificationListener<ScrollNotification>(
        onNotification: (n) {
          if (n.metrics.pixels >= n.metrics.maxScrollExtent - 80) {
            // ignore: discarded_futures
            _loadMore();
          }
          return false;
        },
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.xxl,
          ),
          children: [
            Text(
              'My Orders',
              style: AppTypography.h4(
                color: AppPalette.of(context).textInk,
              ).copyWith(fontSize: 20, height: 28 / 20),
            ),
            const SizedBox(height: AppSpacing.lg),
            _OrderTabSegmentedControl(selected: _tab, onSelect: _selectTab),
            const SizedBox(height: AppSpacing.lg),
            if (_loading)
              Padding(
                padding: EdgeInsets.symmetric(vertical: AppSpacing.xxl),
                child: Center(
                  child: CircularProgressIndicator(
                    color: AppPalette.of(context).brandPrimary,
                  ),
                ),
              )
            else if (_error != null)
              _OrdersErrorState(message: _error!, onRetry: _loadInitial)
            else if (_orders.isEmpty)
              _EmptyOrdersState(
                tab: _tab,
                onBrowseCatalog: widget.onBrowseCatalog,
              )
            else ...[
              for (var i = 0; i < _orders.length; i++) ...[
                if (i > 0) const SizedBox(height: AppSpacing.md),
                OrderListCard(
                  order: _orders[i],
                  onTap: () => _openOrder(_orders[i]),
                ),
              ],
              if (_loadingMore) ...[
                const SizedBox(height: AppSpacing.lg),
                Center(
                  child: SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppPalette.of(context).brandPrimary,
                    ),
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

class _OrderTabSegmentedControl extends StatelessWidget {
  const _OrderTabSegmentedControl({
    required this.selected,
    required this.onSelect,
  });

  final OrderListTab selected;
  final ValueChanged<OrderListTab> onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppPalette.of(context).surfaceMuted,
        borderRadius: AppRadius.smRadius,
      ),
      child: Row(
        children: [
          for (final tab in OrderListTab.values) ...[
            if (tab != OrderListTab.values.first)
              const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: _SegmentButton(
                label: tab.label,
                selected: tab == selected,
                onTap: () => onSelect(tab),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SegmentButton extends StatelessWidget {
  const _SegmentButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppPalette.of(context).surface : Colors.transparent,
      borderRadius: BorderRadius.circular(6),
      elevation: selected ? 1 : 0,
      shadowColor: Colors.black12,
      child: InkWell(
        borderRadius: BorderRadius.circular(6),
        onTap: onTap,
        child: Container(
          height: 36,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style:
                AppTypography.caption(
                  color: selected
                      ? AppPalette.of(context).brandDark
                      : AppPalette.of(context).textSecondary,
                ).copyWith(
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
          ),
        ),
      ),
    );
  }
}

class _OrdersErrorState extends StatelessWidget {
  const _OrdersErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
      child: Column(
        children: [
          Text(
            'Could not load orders',
            style: AppTypography.h4(color: AppPalette.of(context).textInk),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            message,
            style: AppTypography.bodyRegular(
              color: AppPalette.of(context).textSecondary,
            ),
            textAlign: TextAlign.center,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: AppSpacing.lg),
          AppButton(
            label: 'Try again',
            variant: AppButtonVariant.brandFilled,
            onPressed: onRetry,
          ),
        ],
      ),
    );
  }
}

class _EmptyOrdersState extends StatelessWidget {
  const _EmptyOrdersState({required this.tab, this.onBrowseCatalog});

  final OrderListTab tab;
  final VoidCallback? onBrowseCatalog;

  String get _title => switch (tab) {
    OrderListTab.current => 'No current orders',
    OrderListTab.delivered => 'No delivered orders',
    OrderListTab.cancelled => 'No cancelled orders',
  };

  String get _subtitle => switch (tab) {
    OrderListTab.current => "You don't have any active orders right now.",
    OrderListTab.delivered => 'Delivered orders will show up here.',
    OrderListTab.cancelled => "You haven't cancelled any orders.",
  };

  IconData get _icon => switch (tab) {
    OrderListTab.current => Icons.receipt_long_outlined,
    OrderListTab.delivered => Icons.local_shipping_outlined,
    OrderListTab.cancelled => Icons.cancel_outlined,
  };

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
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
              _icon,
              size: 40,
              color: AppPalette.of(context).textTertiary,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            _title,
            style: AppTypography.h4(color: AppPalette.of(context).textInk),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            _subtitle,
            style: AppTypography.bodyRegular(
              color: AppPalette.of(context).textSecondary,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          if (onBrowseCatalog != null) ...[
            const SizedBox(height: AppSpacing.xl),
            SizedBox(
              width: 200,
              child: AppButton(
                label: 'Browse Catalog',
                icon: Icons.grid_view,
                variant: AppButtonVariant.brandFilled,
                onPressed: onBrowseCatalog,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _GuestOrdersPrompt extends StatelessWidget {
  const _GuestOrdersPrompt({this.onBrowseCatalog});

  final VoidCallback? onBrowseCatalog;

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
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  decoration: BoxDecoration(
                    color: AppPalette.of(context).surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppPalette.of(context).borderDefault,
                    ),
                    boxShadow: AppShadows.soft,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 88,
                        height: 88,
                        decoration: BoxDecoration(
                          color: AppPalette.of(context).surfaceTint,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.receipt_long_outlined,
                          size: 40,
                          color: AppPalette.of(context).brandPrimary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      Text(
                        'Sign in to view your orders',
                        style: AppTypography.h3(
                          color: AppPalette.of(context).textInk,
                        ).copyWith(fontSize: 20, height: 28 / 20),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        'Log in or create an account to track your orders '
                        'and reorder your favourite wholesale brands.',
                        style: AppTypography.bodyRegular(
                          color: AppPalette.of(context).textSecondary,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 4,
                        overflow: TextOverflow.ellipsis,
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
                        label: 'Register',
                        variant: AppButtonVariant.secondary,
                        onPressed: () =>
                            Navigator.of(context).pushNamed(AppRoutes.register),
                      ),
                      if (onBrowseCatalog != null) ...[
                        const SizedBox(height: AppSpacing.lg),
                        TextButton(
                          onPressed: onBrowseCatalog,
                          child: Text(
                            'Browse Catalog',
                            style: AppTypography.bodySemibold(
                              color: AppPalette.of(context).brandDark,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
