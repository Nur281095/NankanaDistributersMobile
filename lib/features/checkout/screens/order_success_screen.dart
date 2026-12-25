import 'package:flutter/material.dart';

import '../../../app/app_routes.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/buttons/app_button.dart';
import '../../../core/widgets/feedback/app_toast.dart';
import '../data/checkout_mock_data.dart';

/// Checkout success — Figma `1:2619` (guest) / COD success variant.
class OrderSuccessScreen extends StatelessWidget {
  const OrderSuccessScreen({
    super.key,
    this.orderNumber = CheckoutMockData.orderNumber,
    this.orderId,
    this.isGuest = false,
    this.isCod = true,
  });

  final String orderNumber;
  final int? orderId;
  final bool isGuest;
  final bool isCod;

  factory OrderSuccessScreen.fromArgs(Object? args) {
    if (args is Map) {
      return OrderSuccessScreen(
        orderNumber:
            args['orderNumber'] as String? ?? CheckoutMockData.orderNumber,
        orderId: _readOrderId(args['orderId']),
        isGuest: args['isGuest'] as bool? ?? false,
        isCod: args['isCod'] as bool? ?? true,
      );
    }
    return const OrderSuccessScreen();
  }

  static int? _readOrderId(Object? raw) {
    return switch (raw) {
      final int n => n,
      final num n => n.toInt(),
      final String s => int.tryParse(s.trim()),
      _ => null,
    };
  }

  void _continueShopping(BuildContext context) {
    Navigator.of(context).pushNamedAndRemoveUntil(
      AppRoutes.home,
      (r) => false,
      arguments: {'isGuest': isGuest},
    );
  }

  /// Open the Orders tab (fresh shell) and the placed order when possible.
  void _goToOrders(BuildContext context) {
    final nav = Navigator.of(context);
    final id = orderId;
    nav.pushNamedAndRemoveUntil(
      AppRoutes.home,
      (r) => false,
      arguments: {'isGuest': isGuest, 'initialTab': 3},
    );
    if (id != null && id > 0) {
      // ignore: discarded_futures
      nav.pushNamed(AppRoutes.orderDetail, arguments: {'orderId': id});
    }
  }

  void _whatsappSupport(BuildContext context) {
    AppToast.success(
      context,
      title: 'WhatsApp support',
      message: 'Opening chat with order $orderNumber…',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppPalette.of(context).pageBackgroundCool,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.sm,
              ),
              child: Text(
                'Al Basit Traders',
                style: AppTypography.bodySemibold(
                  color: AppPalette.of(context).brandDark,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.sm,
                  AppSpacing.lg,
                  AppSpacing.xl,
                ),
                child: Column(
                  children: [
                    const SizedBox(height: AppSpacing.xl),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
                      decoration: BoxDecoration(
                        color: AppPalette.of(context).surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppPalette.of(
                            context,
                          ).borderDefault.withValues(alpha: 0.3),
                        ),
                        boxShadow: AppShadows.soft,
                      ),
                      child: Column(
                        children: [
                          Container(
                            width: 88,
                            height: 88,
                            decoration: BoxDecoration(
                              color: AppPalette.of(context).successBg,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppPalette.of(context).successBorder,
                              ),
                            ),
                            child: Icon(
                              Icons.check_circle,
                              size: 48,
                              color: AppPalette.of(context).success,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xl),
                          Text(
                            'Order Placed Successfully!',
                            style: AppTypography.h3(
                              color: AppPalette.of(context).textInk,
                            ),
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            isCod
                                ? 'Your COD order is confirmed. Pay when it arrives.'
                                : 'Thank you — your order has been received.',
                            style: AppTypography.bodyRegular(
                              color: AppPalette.of(context).textSecondary,
                            ),
                            textAlign: TextAlign.center,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: AppSpacing.xl),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.lg,
                              vertical: AppSpacing.md,
                            ),
                            decoration: BoxDecoration(
                              color: AppPalette.of(context).surfaceTint,
                              borderRadius: AppRadius.smRadius,
                              border: Border.all(
                                color: AppPalette.of(context).alertBannerBorder,
                              ),
                            ),
                            child: Column(
                              children: [
                                Text(
                                  'Order number',
                                  style: AppTypography.caption(
                                    color: AppPalette.of(context).textSecondary,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                Text(
                                  orderNumber,
                                  style: AppTypography.h4(
                                    color: AppPalette.of(context).brandDark,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                          if (isGuest) ...[
                            const SizedBox(height: AppSpacing.lg),
                            Text(
                              'Save this order number. Sign up to track '
                              'future orders in the app.',
                              style: AppTypography.bodyRegular(
                                color: AppPalette.of(context).textSecondary,
                              ),
                              textAlign: TextAlign.center,
                              maxLines: 4,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                          const SizedBox(height: AppSpacing.xxl),
                          if (isGuest)
                            AppButton(
                              label: 'Create Account',
                              icon: Icons.person_add_alt_1_outlined,
                              variant: AppButtonVariant.brandFilled,
                              onPressed: () => Navigator.of(
                                context,
                              ).pushNamed(AppRoutes.register),
                            )
                          else
                            AppButton(
                              label: 'Go to Orders',
                              icon: Icons.receipt_long_outlined,
                              variant: AppButtonVariant.brandFilled,
                              onPressed: () => _goToOrders(context),
                            ),
                          const SizedBox(height: AppSpacing.md),
                          AppButton(
                            label: 'Continue Shopping',
                            variant: AppButtonVariant.secondary,
                            onPressed: () => _continueShopping(context),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          TextButton.icon(
                            onPressed: () => _whatsappSupport(context),
                            icon: const Icon(
                              Icons.chat,
                              size: 18,
                              color: AppColors.whatsapp,
                            ),
                            label: Text(
                              'WhatsApp Support',
                              style: AppTypography.bodySemibold(
                                color: AppPalette.of(context).brandDark,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
