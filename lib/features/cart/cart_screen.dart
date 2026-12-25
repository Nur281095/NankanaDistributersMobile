import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/app_routes.dart';
import '../../core/auth/session_controller.dart';
import '../../core/settings/app_settings_controller.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/buttons/app_button.dart';
import '../../core/widgets/feedback/app_toast.dart';
import '../../core/widgets/navigation/app_top_bar.dart';
import '../auth/data/auth_controller.dart';
import 'cart_controller.dart';
import 'models/cart_models.dart';
import 'widgets/cart_checkout_footer.dart';
import 'widgets/cart_empty_state.dart';
import 'widgets/cart_line_item.dart';
import 'widgets/cart_order_summary.dart';
import 'widgets/free_delivery_banner.dart';
import 'widgets/product_quantity_sheet.dart';

/// Cart opened from a shopping screen, with Back returning to that screen.
class CartPage extends ConsumerWidget {
  const CartPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isGuest = ref.watch(sessionControllerProvider).isGuest;
    return Scaffold(
      backgroundColor: AppPalette.of(context).pageBackgroundCool,
      appBar: const AppBackTopBar(title: 'Shopping Cart'),
      body: CartScreen(
        isGuest: isGuest,
        onBrowseCatalog: () => Navigator.of(context).pop(),
      ),
    );
  }
}

/// Stops a second tap while the profile refresh is still running.
bool _checkingShop = false;

/// Cart tab — Figma `1:1651` filled, `1:1798` empty, `1:1852` stock errors.
class CartScreen extends StatelessWidget {
  const CartScreen({super.key, this.onBrowseCatalog, this.isGuest = false});

  final VoidCallback? onBrowseCatalog;
  final bool isGuest;

  Future<void> _onCheckout(BuildContext context, CartController cart) async {
    if (cart.hasBlockingErrors) {
      AppToast.error(
        context,
        title: 'Cart errors',
        message: 'Please resolve cart errors before proceeding.',
      );
      return;
    }
    final navigator = Navigator.of(context);
    final container = ProviderScope.containerOf(context, listen: false);
    final session = container.read(sessionControllerProvider);
    if (isGuest || !session.isAuthenticated) {
      final route = await _askToSignIn(context);
      if (route != null) await navigator.pushNamed(route);
      return;
    }
    if (container.read(appSettingsProvider)?.shopVerificationRequired == true) {
      if (_checkingShop) return;
      _checkingShop = true;
      var user = session.user;
      try {
        user = await container.read(authControllerProvider).refreshProfile();
      } catch (_) {
        // Keep the cached status; the server still enforces it on place-order.
      } finally {
        _checkingShop = false;
      }
      if (!context.mounted) return;
      // Customers order without verification; the server checks their pin.
      if (user?.isCustomer != true &&
          user?.shopVerificationStatus != 'verified') {
        await navigator.pushNamed(AppRoutes.shopVerification);
        return;
      }
    }
    await navigator.pushNamed(AppRoutes.checkout);
  }

  /// Returns the route to open, or null when the guest keeps browsing.
  Future<String?> _askToSignIn(BuildContext context) {
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign in to order'),
        content: const Text(
          'Sign in, or create a Shop or Customer account, to place your '
          'order. Your cart will be kept.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(AppRoutes.register),
            child: const Text('Create account'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(AppRoutes.login),
            child: const Text('Sign in'),
          ),
        ],
      ),
    );
  }

  Future<void> _bump(
    BuildContext context,
    CartController cart,
    CartLine line,
    int delta,
  ) async {
    if (delta > 0) {
      await showProductQuantitySheet(
        context: context,
        cart: cart,
        productId: line.productId,
        name: line.name,
        unitPrice: line.unitPrice,
        originalUnitPrice: line.originalUnitPrice,
        imageAsset: line.imageAsset,
        unitLabel: line.unitLabel,
        sku: line.sku,
        stockQuantity: line.availableStock,
        itemsPerCarton: line.itemsPerCarton,
        packLabel: line.packLabel,
        alreadyViewingCart: true,
      );
      return;
    }

    final message = await cart.updateLineQuantity(
      line.id,
      line.quantity + delta,
    );
    if (message != null && context.mounted) {
      AppToast.warning(context, title: 'Stock limit', message: message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = CartScope.of(context);

    if (cart.isSyncing && cart.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (cart.syncError != null && cart.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                cart.syncError!,
                textAlign: TextAlign.center,
                style: AppTypography.bodyRegular(
                  color: AppPalette.of(context).textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              AppButton(label: 'Retry', onPressed: () => cart.refresh()),
            ],
          ),
        ),
      );
    }

    if (cart.isEmpty) {
      return CartEmptyState(onBrowseCatalog: onBrowseCatalog);
    }

    final stockErrorsLayout =
        cart.demoMode == CartDemoMode.stockErrors ||
        cart.hasBlockingErrors ||
        cart.items.any((i) => i.status == CartLineStatus.limitedStock);

    if (stockErrorsLayout && cart.items.any((i) => i.hasStockIssue)) {
      return _StockErrorsBody(
        cart: cart,
        onBrowseCatalog: onBrowseCatalog,
        onCheckout: () => _onCheckout(context, cart),
        onBump: (line, delta) => _bump(context, cart, line, delta),
      );
    }

    return _FilledBody(
      cart: cart,
      onCheckout: () => _onCheckout(context, cart),
      onBump: (line, delta) => _bump(context, cart, line, delta),
    );
  }
}

class _FilledBody extends StatelessWidget {
  const _FilledBody({
    required this.cart,
    required this.onCheckout,
    required this.onBump,
  });

  final CartController cart;
  final VoidCallback onCheckout;
  final FutureOr<void> Function(CartLine line, int delta) onBump;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: RefreshIndicator(
            color: AppPalette.of(context).brandPrimary,
            onRefresh: cart.refresh,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.xl,
              ),
              children: [
                FreeDeliveryBanner(
                  progress: cart.freeDeliveryProgress,
                  remaining: cart.freeDeliveryRemaining,
                  unlocked: cart.freeDeliveryUnlocked,
                ),
                const SizedBox(height: AppSpacing.xl),
                for (var i = 0; i < cart.items.length; i++) ...[
                  if (i > 0) const SizedBox(height: AppSpacing.lg),
                  CartLineItemCard(
                    line: cart.items[i],
                    compact: true,
                    onIncrement: () => onBump(cart.items[i], 1),
                    onDecrement: () => onBump(cart.items[i], -1),
                    onRemove: () => cart.removeLine(cart.items[i].id),
                  ),
                ],
              ],
            ),
          ),
        ),
        CartCheckoutFooter(
          subtotalLabel: formatRs(cart.subtotal, withDecimals: true),
          showDelivery: cart.deliveryFee > 0,
          deliveryLabel: cart.deliveryIsFree
              ? 'Free'
              : formatRs(cart.deliveryFee, withDecimals: true),
          deliveryIsFree: cart.deliveryIsFree,
          showTax: cart.taxPercent > 0 || cart.taxAmount > 0,
          taxLabel: 'Tax (${formatTaxPercent(cart.taxPercent)}%)',
          taxValue: formatRs(cart.taxAmount, withDecimals: true),
          totalLabel: formatRs(cart.checkoutTotal, withDecimals: true),
          onCheckout: onCheckout,
        ),
      ],
    );
  }
}

class _StockErrorsBody extends StatelessWidget {
  const _StockErrorsBody({
    required this.cart,
    required this.onCheckout,
    required this.onBump,
    this.onBrowseCatalog,
  });

  final CartController cart;
  final VoidCallback onCheckout;
  final FutureOr<void> Function(CartLine line, int delta) onBump;
  final VoidCallback? onBrowseCatalog;

  @override
  Widget build(BuildContext context) {
    final blocked = cart.hasBlockingErrors;

    return RefreshIndicator(
      color: AppPalette.of(context).brandPrimary,
      onRefresh: cart.refresh,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.xxl,
        ),
        children: [
          Text(
            'Your Cart',
            style: AppTypography.h1(
              color: AppPalette.of(context).textInk,
            ).copyWith(fontSize: 24, height: 32 / 24),
          ),
          const SizedBox(height: AppSpacing.lg),
          for (var i = 0; i < cart.items.length; i++) ...[
            if (i > 0) const SizedBox(height: AppSpacing.lg),
            CartLineItemCard(
              line: cart.items[i],
              compact: false,
              onIncrement:
                  cart.items[i].isUnavailable || cart.items[i].isNotAdded
                  ? null
                  : () => onBump(cart.items[i], 1),
              onDecrement: cart.items[i].isUnavailable
                  ? null
                  : () => onBump(cart.items[i], -1),
              onRemove: () => cart.removeLine(cart.items[i].id),
            ),
          ],
          const SizedBox(height: AppSpacing.xl),
          CartOrderSummary(
            itemCount: cart.chargeableItemCount,
            subtotal: cart.subtotal,
            deliveryFee: cart.deliveryFee,
            deliveryIsFree: cart.deliveryIsFree,
            taxPercent: cart.taxPercent,
            tax: cart.taxAmount,
            total: cart.checkoutTotal,
            checkoutEnabled: !blocked,
            onCheckout: onCheckout,
            errorHint: blocked
                ? 'Please resolve cart errors before proceeding.'
                : null,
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
    );
  }
}
