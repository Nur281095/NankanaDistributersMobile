import 'package:flutter/material.dart';

import '../theme/theme.dart';
import 'widgets.dart';

/// Visual QA harness mirroring Figma node 1:2 ("Component Library
/// Reference"). Not a real app screen — use it to sanity-check tokens and
/// shared widgets against the design after every theme change.
///
/// Temporarily wired as the app's `home` in `main.dart` for Phase 0; later
/// phases will replace it with the real navigation shell.
class ComponentLibraryPreviewScreen extends StatefulWidget {
  const ComponentLibraryPreviewScreen({super.key});

  @override
  State<ComponentLibraryPreviewScreen> createState() =>
      _ComponentLibraryPreviewScreenState();
}

class _ComponentLibraryPreviewScreenState
    extends State<ComponentLibraryPreviewScreen> {
  int _navIndex = 0;
  int _quantity = 12;
  bool _paymentIsBankTransfer = true;
  bool _obscurePassword = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppHomeTopBar(
        topInset: MediaQuery.paddingOf(context).top,
        showNotificationDot: true,
      ),
      floatingActionButton: const WhatsAppFab(),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      bottomNavigationBar: AppBottomNavBar(
        currentIndex: _navIndex,
        onTap: (i) => setState(() => _navIndex = i),
        items: const [
          AppBottomNavItem(icon: Icons.home, label: 'Home'),
          AppBottomNavItem(icon: Icons.grid_view, label: 'Catalog'),
          AppBottomNavItem(
            icon: Icons.shopping_cart_outlined,
            label: 'Cart',
            badgeCount: 3,
          ),
          AppBottomNavItem(icon: Icons.receipt_long_outlined, label: 'Orders'),
          AppBottomNavItem(icon: Icons.person_outline, label: 'Account'),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.xl,
          AppSpacing.lg,
          AppSpacing.xxxl,
        ),
        children: [
          Text(
            'Component Library',
            style: AppTypography.displayH2(
              color: AppPalette.of(context).brandDark,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Reference design system for wholesale FMCG distribution platform.',
            style: AppTypography.bodyRegular(
              color: AppPalette.of(context).textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.xxl),
          _Section(
            title: '1. Buttons',
            children: [
              const AppButton(
                label: 'Place Order',
                icon: Icons.shopping_cart_checkout,
                onPressed: null,
              ),
              const SizedBox(height: AppSpacing.md),
              const AppButton(label: 'Processing...', isLoading: true),
              const SizedBox(height: AppSpacing.md),
              const AppButton(label: 'Out of Stock', onPressed: null),
              const SizedBox(height: AppSpacing.lg),
              AppButton(
                label: 'Add More Items',
                variant: AppButtonVariant.secondary,
                onPressed: () {},
              ),
              const SizedBox(height: AppSpacing.md),
              AppButton(
                label: 'See All Products',
                variant: AppButtonVariant.ghost,
                onPressed: () {},
              ),
              const SizedBox(height: AppSpacing.md),
              AppButton(
                label: 'Remove from Cart',
                variant: AppButtonVariant.destructive,
                onPressed: () {},
              ),
            ],
          ),
          _Section(
            title: '2. Form Elements',
            children: [
              const AppTextField(
                label: 'Phone Number',
                prefixText: '+92',
                hintText: '3XX XXXXXXX',
              ),
              const SizedBox(height: AppSpacing.lg),
              AppTextField(
                label: 'Search Products',
                hintText: 'Search brands, SKUs...',
                leadingIcon: Icons.search,
                filled: true,
              ),
              const SizedBox(height: AppSpacing.lg),
              AppTextField(
                label: 'Password',
                hintText: 'secretpassword',
                obscureText: _obscurePassword,
                trailingIcon: _obscurePassword
                    ? Icons.visibility_off
                    : Icons.visibility,
                onTrailingIconTap: () =>
                    setState(() => _obscurePassword = !_obscurePassword),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                'Payment Method',
                style: AppTypography.bodySemibold(
                  color: AppPalette.of(context).textPrimary,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              AppRadioTile(
                icon: Icons.account_balance,
                title: 'Bank Transfer',
                subtitle: 'Direct IBFT to company account',
                selected: _paymentIsBankTransfer,
                onTap: () => setState(() => _paymentIsBankTransfer = true),
              ),
              const SizedBox(height: AppSpacing.sm),
              AppRadioTile(
                icon: Icons.payments_outlined,
                title: 'Cash on Delivery',
                subtitle: 'Pay directly to delivery agent',
                selected: !_paymentIsBankTransfer,
                onTap: () => setState(() => _paymentIsBankTransfer = false),
              ),
            ],
          ),
          _Section(
            title: '3. Product Display Grid',
            children: [
              ProductCard(
                brand: 'Nestlé',
                title: 'Nido FortiGrow Milk Powder 1kg Tin',
                price: 'PKR 195',
                originalPrice: 'PKR 205',
                discountLabel: '5% Off',
                minOrderNote: '12 items per carton',
                quantity: _quantity,
                onDecrement: () =>
                    setState(() => _quantity = (_quantity - 1).clamp(0, 999)),
                onIncrement: () => setState(() => _quantity++),
              ),
              const SizedBox(height: AppSpacing.lg),
              ProductCard(
                brand: 'Unilever',
                title: 'Surf Excel Washing Powder 500g Pouch',
                price: 'PKR 450',
                inStock: false,
                onNotifyMe: () {},
              ),
            ],
          ),
          _Section(
            title: '4. Feedback & Indicators',
            children: [
              Text(
                'Order Status Badges',
                style: AppTypography.caption(
                  color: AppPalette.of(context).textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              const Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  StatusBadge(status: OrderStatus.delivered),
                  StatusBadge(status: OrderStatus.pendingProcessing),
                  StatusBadge(status: OrderStatus.cancelled),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              const AlertBanner(
                message: 'Add PKR 5,400 more for Free Delivery!',
                progress: 0.75,
              ),
              const SizedBox(height: AppSpacing.lg),
              const ListItemSkeleton(),
            ],
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xl),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppPalette.of(context).surface,
          border: Border.all(color: AppPalette.of(context).borderDefault),
          borderRadius: AppRadius.smRadius,
        ),
        child: Padding(
          padding: const EdgeInsets.all(17),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: AppPalette.of(context).borderLight,
                    ),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 5),
                  child: Text(
                    title,
                    style: AppTypography.h3(
                      color: AppPalette.of(context).brandDark,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              ...children,
            ],
          ),
        ),
      ),
    );
  }
}
