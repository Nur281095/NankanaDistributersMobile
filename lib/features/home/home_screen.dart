import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/app_routes.dart';
import '../../core/auth/session_controller.dart';
import '../../core/network/error_presenter.dart';
import '../../core/settings/app_settings_controller.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/buttons/app_button.dart';
import '../../core/widgets/feedback/app_toast.dart';
import '../cart/cart_controller.dart';
import '../cart/widgets/product_quantity_sheet.dart';
import '../loyalty/loyalty_balance_card.dart';
import '../loyalty/providers.dart';
import 'data/home_feed_controller.dart';
import 'home_link_navigator.dart';
import 'models/home_models.dart';
import 'widgets/home_empty_state.dart';
import 'widgets/home_guest_content.dart';
import 'widgets/home_loading_skeleton.dart';
import 'widgets/home_order_editor.dart';
import 'widgets/home_section_header.dart';
import 'widgets/home_sections.dart';

/// Home feed tab — Figma `1:594` / `1:669` / `1:806` / `1:861`.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({
    super.key,
    this.isGuest = false,
    this.initialState = HomeFeedState.loading,
    this.onBrowseCatalog,
    this.onViewCart,
  });

  final bool isGuest;

  /// Kept for tests / preview overrides; live feed uses [homeFeedControllerProvider].
  final HomeFeedState initialState;
  final VoidCallback? onBrowseCatalog;
  final VoidCallback? onViewCart;

  @override
  ConsumerState<HomeScreen> createState() => HomeScreenState();
}

class HomeScreenState extends ConsumerState<HomeScreen> {
  Future<void> refresh() {
    ref.invalidate(loyaltySummaryProvider);
    return ref.read(homeFeedControllerProvider.notifier).refresh();
  }

  /// Test helper — triggers a refresh to re-enter loading.
  void setFeedState(HomeFeedState state) {
    if (state == HomeFeedState.loading) {
      refresh();
    }
  }

  Future<void> _increment(HomeProduct product) async {
    if (!product.inStock) {
      AppToast.warning(
        context,
        title: 'Out of stock',
        message: 'This product is currently unavailable.',
      );
      return;
    }
    await showProductQuantitySheet(
      context: context,
      cart: CartScope.of(context),
      productId: product.id,
      name: product.brand.isEmpty
          ? product.name
          : '${product.brand} ${product.name}',
      unitPrice: product.unitPrice > 0
          ? product.unitPrice
          : parsePriceSafe(product.priceLabel),
      originalUnitPrice: product.originalPriceLabel == null
          ? null
          : parsePriceSafe(product.originalPriceLabel!),
      imageAsset: product.imageAsset,
      unitLabel: product.unit,
      sku: product.sku,
      stockQuantity: product.stockQuantity,
      itemsPerCarton: product.itemsPerCarton,
      packLabel: product.packLabel,
      onViewCart: widget.onViewCart,
    );
  }

  Future<void> _decrement(HomeProduct product) async {
    await CartScope.of(context).decrementProduct(product.id);
  }

  void _openProduct(HomeProduct product) {
    Navigator.of(
      context,
    ).pushNamed(AppRoutes.productDetail, arguments: product.id);
  }

  Future<void> _editSectionOrder(HomeSection section) async {
    final api = ref.read(homeApiProvider);
    final result = await showModalBottomSheet<HomeOrderEditorResult>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      isDismissible: false,
      enableDrag: false,
      builder: (context) => HomeOrderEditor(
        section: section,
        onSave: (itemIds) => api.saveSectionOrder(
          sectionId: section.id!,
          revision: section.orderRevision!,
          itemIds: itemIds,
        ),
      ),
    );
    if (result == null || !mounted) return;
    await refresh();
    if (mounted && result == HomeOrderEditorResult.saved) {
      AppToast.success(context, title: 'Section order saved');
    }
  }

  @override
  Widget build(BuildContext context) {
    final feed = ref.watch(homeFeedControllerProvider);
    final canEdit = ref.watch(
      sessionControllerProvider.select(
        (session) =>
            session.isAuthenticated && session.user?.canEditHomeLayout == true,
      ),
    );
    final cart = CartScope.of(context);
    final quantities = {
      for (final item in cart.items) item.productId: item.quantity,
    };

    final switchOn = ref.watch(
      appSettingsProvider.select((s) => s?.shopVerificationRequired == true),
    );
    final unverifiedShop = ref.watch(
      sessionControllerProvider.select((session) {
        final user = session.user;
        return session.isAuthenticated &&
            user != null &&
            !user.isCustomer &&
            user.shopVerificationStatus != 'verified';
      }),
    );

    final content = feed.when(
      loading: () => const HomeLoadingSkeleton(),
      error: (error, _) => _HomeErrorState(
        message: presentApiError(error),
        onRetry: () => ref.read(homeFeedControllerProvider.notifier).refresh(),
      ),
      data: (sections) {
        if (sections.isEmpty) {
          return HomeEmptyState(onBrowseCatalog: widget.onBrowseCatalog);
        }

        final body = _PopulatedFeed(
          sections: sections,
          onBrowseCatalog: widget.onBrowseCatalog,
          quantities: quantities,
          onIncrement: _increment,
          onDecrement: _decrement,
          onProductTap: _openProduct,
          onEditOrder: canEdit && !widget.isGuest ? _editSectionOrder : null,
        );

        if (widget.isGuest) {
          final sectionWidgets = _sectionWidgets(
            context,
            sections: sections,
            quantities: quantities,
            onBrowseCatalog: widget.onBrowseCatalog,
            onIncrement: _increment,
            onDecrement: _decrement,
            onProductTap: _openProduct,
          );
          return RefreshIndicator(
            color: AppPalette.of(context).brandPrimary,
            onRefresh: refresh,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.only(bottom: AppSpacing.xxxl),
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                  child: GuestWelcomeBanner(
                    onRegister: () =>
                        Navigator.of(context).pushNamed(AppRoutes.register),
                    onSignIn: () =>
                        Navigator.of(context).pushNamed(AppRoutes.login),
                  ),
                ),
                for (var i = 0; i < sectionWidgets.length; i++) ...[
                  SizedBox(height: i == 0 ? AppSpacing.xl : AppSpacing.xl),
                  sectionWidgets[i],
                ],
                const SizedBox(height: AppSpacing.xl),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: GuestInfoCards(),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          color: AppPalette.of(context).brandPrimary,
          onRefresh: refresh,
          child: body,
        );
      },
    );

    // Always a Column, so the feed keeps its state when a banner appears.
    return Column(
      children: [
        if (switchOn && unverifiedShop)
          Material(
            color: AppPalette.of(context).surface,
            child: ListTile(
              leading: const Icon(Icons.storefront_outlined),
              title: const Text('Verify to get shop rates'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () =>
                  Navigator.of(context).pushNamed(AppRoutes.shopVerification),
            ),
          ),
        if (!widget.isGuest) const LoyaltyBalanceCard(),
        Expanded(child: content),
      ],
    );
  }
}

double parsePriceSafe(String label) {
  final cleaned = label.replaceAll(RegExp(r'[^\d.]'), '');
  return double.tryParse(cleaned) ?? 0;
}

class _HomeErrorState extends StatelessWidget {
  const _HomeErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.wifi_off_rounded,
              size: 48,
              color: AppPalette.of(context).textTertiary,
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Couldn’t load home',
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
            ),
            const SizedBox(height: AppSpacing.xl),
            AppButton(
              label: 'Try again',
              icon: Icons.refresh,
              onPressed: onRetry,
            ),
          ],
        ),
      ),
    );
  }
}

class _PopulatedFeed extends StatelessWidget {
  const _PopulatedFeed({
    required this.sections,
    this.onBrowseCatalog,
    required this.quantities,
    required this.onIncrement,
    required this.onDecrement,
    required this.onProductTap,
    this.onEditOrder,
  });

  final List<HomeSection> sections;
  final VoidCallback? onBrowseCatalog;
  final Map<String, int> quantities;
  final FutureOr<void> Function(HomeProduct product) onIncrement;
  final FutureOr<void> Function(HomeProduct product) onDecrement;
  final void Function(HomeProduct product) onProductTap;
  final ValueChanged<HomeSection>? onEditOrder;

  @override
  Widget build(BuildContext context) {
    final widgets = _sectionWidgets(
      context,
      sections: sections,
      quantities: quantities,
      onBrowseCatalog: onBrowseCatalog,
      onIncrement: onIncrement,
      onDecrement: onDecrement,
      onProductTap: onProductTap,
      onEditOrder: onEditOrder,
    );

    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: AppSpacing.xxxl),
      itemCount: widgets.length,
      itemBuilder: (context, index) {
        return Padding(
          padding: EdgeInsets.only(top: index == 0 ? 0 : AppSpacing.xl),
          child: widgets[index],
        );
      },
    );
  }
}

List<Widget> _sectionWidgets(
  BuildContext context, {
  required List<HomeSection> sections,
  required Map<String, int> quantities,
  required VoidCallback? onBrowseCatalog,
  required FutureOr<void> Function(HomeProduct product) onIncrement,
  required FutureOr<void> Function(HomeProduct product) onDecrement,
  required void Function(HomeProduct product) onProductTap,
  ValueChanged<HomeSection>? onEditOrder,
}) {
  final widgets = <Widget>[];
  var index = 0;

  while (index < sections.length) {
    if (sections[index].type == HomeSectionType.banner) {
      final banners = <HomeBannerSlide>[];
      while (index < sections.length &&
          sections[index].type == HomeSectionType.banner) {
        final section = sections[index];
        final image = section.bannerAsset;
        if (image != null && image.isNotEmpty) {
          banners.add(
            HomeBannerSlide(
              imageAsset: image,
              onTap: () => openHomeLink(context, section.bannerLink),
            ),
          );
        }
        index++;
      }
      if (banners.isNotEmpty) {
        widgets.add(HomeBannerSlider(banners: banners));
      }
      continue;
    }

    final section = sections[index];
    if (section.type == HomeSectionType.productCollection &&
        section.products.isEmpty &&
        !(section.hasOrderOverride && onEditOrder != null)) {
      index++;
      continue;
    }

    final canReorder =
        onEditOrder != null &&
        section.id != null &&
        section.orderRevision != null;
    final editButton =
        canReorder &&
            ((section.products.length > 1 || section.hasOrderOverride) &&
                    section.products.every(
                      (product) => int.tryParse(product.id) != null,
                    ) ||
                section.slides.length > 1 &&
                    section.slides.every((slide) => slide.id != null))
        ? TextButton(
            onPressed: () => onEditOrder(section),
            child: const Text('Edit order'),
          )
        : null;
    final content = _buildSection(
      context,
      section,
      quantities: quantities,
      onBrowseCatalog: onBrowseCatalog,
      onIncrement: onIncrement,
      onDecrement: onDecrement,
      onProductTap: onProductTap,
      editButton: editButton,
    );
    widgets.add(
      editButton == null || section.type == HomeSectionType.productCollection
          ? content
          : Column(
              children: [
                HomeSectionHeader(
                  title: section.title ?? '',
                  trailing: editButton,
                ),
                content,
              ],
            ),
    );
    index++;
  }

  return widgets;
}

Widget _buildSection(
  BuildContext context,
  HomeSection section, {
  required Map<String, int> quantities,
  required VoidCallback? onBrowseCatalog,
  required FutureOr<void> Function(HomeProduct product) onIncrement,
  required FutureOr<void> Function(HomeProduct product) onDecrement,
  required void Function(HomeProduct product) onProductTap,
  Widget? editButton,
}) {
  switch (section.type) {
    case HomeSectionType.slider:
      return HomeSliderSection(
        slides: section.slides,
        autoplay: section.autoplay,
        intervalMs: section.intervalMs,
        onSlideTap: (slide) => openHomeLink(context, slide.link),
      );
    case HomeSectionType.promoSlider:
      if (section.slides.isEmpty) return const SizedBox.shrink();
      return HomeBannerSlider(
        banners: [
          for (final slide in section.slides)
            HomeBannerSlide(
              imageAsset: slide.imageAsset,
              onTap: () => openHomeLink(context, slide.link),
            ),
        ],
        autoplay: section.autoplay,
        intervalMs: section.intervalMs,
      );
    case HomeSectionType.banner:
      final image = section.bannerAsset;
      if (image == null || image.isEmpty) return const SizedBox.shrink();
      return HomeBannerSlider(
        banners: [
          HomeBannerSlide(
            imageAsset: image,
            onTap: () => openHomeLink(context, section.bannerLink),
          ),
        ],
      );
    case HomeSectionType.productCollection:
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HomeSectionHeader(
            title: section.title ?? '',
            actionLabel: section.seeAllLabel,
            onAction: onBrowseCatalog,
            trailing: editButton,
          ),
          if (section.products.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.lg),
            HomeProductRail(
              products: section.products,
              quantities: quantities,
              onIncrement: onIncrement,
              onDecrement: onDecrement,
              onProductTap: onProductTap,
            ),
          ],
        ],
      );
  }
}
