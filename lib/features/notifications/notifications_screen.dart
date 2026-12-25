import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/app_routes.dart';
import '../../core/network/error_presenter.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/buttons/app_button.dart';
import '../../core/widgets/feedback/app_toast.dart';
import '../../core/widgets/feedback/skeleton_loader.dart';
import '../../core/widgets/navigation/app_top_bar.dart';
import 'data/notifications_providers.dart';
import 'models/notification_models.dart';

/// Notifications inbox — list / mark-read / mark-all / order deep-links.
class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({
    super.key,
    this.isGuest = false,
    this.initialState,
  });

  final bool isGuest;
  final NotificationsViewState? initialState;

  factory NotificationsScreen.fromArgs(Object? args) {
    if (args is Map) {
      final isGuest = args['isGuest'] == true;
      final stateArg = args['viewState'];
      NotificationsViewState? viewState;
      if (stateArg is NotificationsViewState) {
        viewState = stateArg;
      } else if (stateArg is String) {
        for (final v in NotificationsViewState.values) {
          if (v.name == stateArg) {
            viewState = v;
            break;
          }
        }
      }
      return NotificationsScreen(isGuest: isGuest, initialState: viewState);
    }
    if (args is bool) return NotificationsScreen(isGuest: args);
    return const NotificationsScreen();
  }

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  NotificationsViewState _state = NotificationsViewState.loading;
  final List<AppNotification> _items = [];
  bool _loadingMore = false;
  bool _markingAll = false;
  String? _error;
  int _page = 1;
  bool _hasMore = true;

  @override
  void initState() {
    super.initState();
    if (widget.isGuest || widget.initialState == NotificationsViewState.guest) {
      _state = NotificationsViewState.guest;
      return;
    }
    // ignore: discarded_futures
    _loadInitial();
  }

  Future<void> _loadInitial() async {
    setState(() {
      _state = NotificationsViewState.loading;
      _error = null;
      _page = 1;
      _hasMore = true;
    });

    try {
      final page = await ref.read(notificationsApiProvider).list(page: 1);
      if (!mounted) return;
      setState(() {
        _items
          ..clear()
          ..addAll(page.items);
        _hasMore = page.hasMorePages;
        _page = page.meta.currentPage;
        _state = _items.isEmpty
            ? NotificationsViewState.empty
            : NotificationsViewState.populated;
      });
      await ref.read(unreadCountProvider.notifier).refresh();
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = presentApiError(error);
        _state = NotificationsViewState.empty;
        _items.clear();
      });
    }
  }

  Future<void> _loadMore() async {
    if (_loadingMore ||
        !_hasMore ||
        _state != NotificationsViewState.populated) {
      return;
    }
    setState(() => _loadingMore = true);

    try {
      final nextPage = _page + 1;
      final page = await ref
          .read(notificationsApiProvider)
          .list(page: nextPage);
      if (!mounted) return;
      setState(() {
        _items.addAll(page.items);
        _hasMore = page.hasMorePages;
        _page = page.meta.currentPage;
        _loadingMore = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loadingMore = false);
    }
  }

  bool get _hasUnread => _items.any((n) => n.unread);

  Future<void> _markAllRead() async {
    if (_markingAll || !_hasUnread) return;
    setState(() => _markingAll = true);
    try {
      await ref.read(notificationsApiProvider).markAllRead();
      if (!mounted) return;
      setState(() {
        for (var i = 0; i < _items.length; i++) {
          _items[i] = _items[i].copyWith(unread: false);
        }
        _markingAll = false;
      });
      ref.read(unreadCountProvider.notifier).clear();
      AppToast.success(
        context,
        title: 'Notifications',
        message: 'All notifications marked as read.',
      );
    } catch (error) {
      if (!mounted) return;
      setState(() => _markingAll = false);
      AppToast.error(
        context,
        title: 'Could not update',
        message: presentApiError(error),
      );
    }
  }

  Future<void> _onTapNotification(AppNotification notification) async {
    if (notification.unread) {
      final id = notification.numericId;
      if (id != null) {
        try {
          await ref.read(notificationsApiProvider).markRead(id);
          ref.read(unreadCountProvider.notifier).decrement();
        } catch (_) {
          // Still open deep-link; list will refresh later.
        }
      }
      if (!mounted) return;
      setState(() {
        final index = _items.indexWhere((n) => n.id == notification.id);
        if (index != -1) {
          _items[index] = _items[index].copyWith(unread: false);
        }
      });
    }

    if (notification.opensOrder) {
      await Navigator.of(context).pushNamed(
        AppRoutes.orderDetail,
        arguments: {'orderId': notification.orderId},
      );
    } else if (notification.offerId case final int offerId) {
      await Navigator.of(
        context,
      ).pushNamed(AppRoutes.offerDetail, arguments: {'offerId': '$offerId'});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppPalette.of(context).pageBackgroundCool,
      appBar: AppBackTopBar(
        title: 'Notifications',
        actions: _state == NotificationsViewState.populated && _hasUnread
            ? [
                IconButton(
                  tooltip: 'Mark all as read',
                  icon: _markingAll
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.done_all, size: 20),
                  onPressed: _markingAll ? null : _markAllRead,
                ),
              ]
            : null,
      ),
      body: switch (_state) {
        NotificationsViewState.loading => const _LoadingSkeleton(),
        NotificationsViewState.guest => const _GuestPrompt(),
        NotificationsViewState.empty =>
          _error != null
              ? _ErrorState(message: _error!, onRetry: _loadInitial)
              : const _EmptyState(),
        NotificationsViewState.populated => RefreshIndicator(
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
            child: _PopulatedList(
              items: _items,
              loadingMore: _loadingMore,
              onTap: _onTapNotification,
            ),
          ),
        ),
      },
    );
  }
}

class _LoadingSkeleton extends StatelessWidget {
  const _LoadingSkeleton();

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(AppSpacing.lg),
      itemCount: 5,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
      itemBuilder: (_, _) => const ListItemSkeleton(),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Could not load notifications',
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
      ),
    );
  }
}

class _GuestPrompt extends StatelessWidget {
  const _GuestPrompt();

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
                        Icons.notifications_none,
                        size: 40,
                        color: AppPalette.of(context).brandPrimary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    Text(
                      'Sign in for notifications',
                      style: AppTypography.h3(
                        color: AppPalette.of(context).textInk,
                      ).copyWith(fontSize: 20, height: 28 / 20),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'Log in to get order updates, offers, and stock '
                      'alerts sent straight to your inbox.',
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
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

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
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 96,
                    height: 96,
                    decoration: BoxDecoration(
                      color: AppPalette.of(context).surfaceMuted,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.notifications_none,
                      size: 40,
                      color: AppPalette.of(context).textTertiary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    "You're all caught up",
                    style: AppTypography.h4(
                      color: AppPalette.of(context).textInk,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'New notifications about your orders and offers will '
                    'show up here.',
                    style: AppTypography.bodyRegular(
                      color: AppPalette.of(context).textSecondary,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _PopulatedList extends StatelessWidget {
  const _PopulatedList({
    required this.items,
    required this.onTap,
    this.loadingMore = false,
  });

  final List<AppNotification> items;
  final ValueChanged<AppNotification> onTap;
  final bool loadingMore;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(AppSpacing.lg),
      itemCount: items.length + (loadingMore ? 1 : 0),
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
      itemBuilder: (context, i) {
        if (i >= items.length) {
          return Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
            child: Center(
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppPalette.of(context).brandPrimary,
                ),
              ),
            ),
          );
        }
        return _NotificationRow(
          notification: items[i],
          onTap: () => onTap(items[i]),
        );
      },
    );
  }
}

class _NotificationRow extends StatelessWidget {
  const _NotificationRow({required this.notification, required this.onTap});

  final AppNotification notification;
  final VoidCallback onTap;

  _TypeVisual _visual(BuildContext context) => switch (notification.type) {
    NotificationType.order => _TypeVisual(
      icon: Icons.receipt_long_outlined,
      color: AppPalette.of(context).brandDark,
      bg: AppPalette.of(context).statusReceivedBg,
    ),
    NotificationType.offer => _TypeVisual(
      icon: Icons.local_offer_outlined,
      color: AppPalette.of(context).isDark
          ? AppPalette.of(context).warningText
          : AppColors.textOnOrange,
      bg: AppPalette.of(context).warningBg,
    ),
    NotificationType.lowStock => _TypeVisual(
      icon: Icons.warning_amber_outlined,
      color: AppPalette.of(context).warningText,
      bg: AppPalette.of(context).warningBg,
    ),
    NotificationType.payment => _TypeVisual(
      icon: Icons.payments_outlined,
      color: AppPalette.of(context).statusPaidText,
      bg: AppPalette.of(context).statusPaidBg,
    ),
    NotificationType.system => _TypeVisual(
      icon: Icons.info_outline,
      color: AppPalette.of(context).textSecondary,
      bg: AppPalette.of(context).surfaceMuted,
    ),
    NotificationType.admin => _TypeVisual(
      icon: Icons.admin_panel_settings_outlined,
      color: AppPalette.of(context).brandPrimary,
      bg: AppPalette.of(context).surfaceTint,
    ),
  };

  @override
  Widget build(BuildContext context) {
    final visual = _visual(context);
    return Material(
      color: AppPalette.of(context).surface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: notification.unread
                  ? AppPalette.of(context).brandDark.withValues(alpha: 0.25)
                  : AppPalette.of(context).borderDefault,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (notification.unread)
                Padding(
                  padding: const EdgeInsets.only(top: 6, right: AppSpacing.sm),
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: AppPalette.of(context).danger,
                      shape: BoxShape.circle,
                    ),
                  ),
                )
              else
                const SizedBox(width: 8 + AppSpacing.sm),
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: visual.bg,
                  shape: BoxShape.circle,
                ),
                child: Icon(visual.icon, size: 18, color: visual.color),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            notification.title,
                            style:
                                (notification.unread
                                        ? AppTypography.bodySemibold(
                                            color: AppPalette.of(
                                              context,
                                            ).textInk,
                                          )
                                        : AppTypography.bodyRegular(
                                            color: AppPalette.of(
                                              context,
                                            ).textInk,
                                          ))
                                    .copyWith(
                                      fontWeight: notification.unread
                                          ? FontWeight.w700
                                          : FontWeight.w600,
                                    ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Flexible(
                          flex: 0,
                          child: Text(
                            notification.timeLabel,
                            style: AppTypography.caption(
                              color: AppPalette.of(context).textSecondary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            softWrap: false,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      notification.body,
                      style: AppTypography.bodyRegular(
                        color: AppPalette.of(context).textSecondary,
                      ),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TypeVisual {
  const _TypeVisual({
    required this.icon,
    required this.color,
    required this.bg,
  });

  final IconData icon;
  final Color color;
  final Color bg;
}
