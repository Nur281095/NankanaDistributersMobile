import 'package:flutter/material.dart';

import '../../app/app_routes.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/buttons/app_button.dart';

/// Welcome & Guest Entry — Figma `1:252`.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.pageBackgroundCool,
      body: Column(
        children: [
          Expanded(
            flex: 45,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  'assets/images/welcome_hero.jpg',
                  fit: BoxFit.cover,
                ),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0x00F7FAFB),
                        Color(0x66F7FAFB),
                        Color(0xFFF7FAFB),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  left: 16,
                  top: MediaQuery.paddingOf(context).top + 16,
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.pageBackgroundCool,
                      borderRadius: AppRadius.smRadius,
                      boxShadow: AppShadows.soft,
                    ),
                    child: const Icon(
                      Icons.inventory_2_outlined,
                      size: 20,
                      color: AppColors.brandPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 55,
            child: Transform.translate(
              offset: const Offset(0, -24),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
                decoration: const BoxDecoration(
                  color: AppColors.pageBackgroundCool,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                  boxShadow: [
                    BoxShadow(
                      color: Color(0x0D000000),
                      offset: Offset(0, -4),
                      blurRadius: 12,
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Text(
                      'Nankana Distributors',
                      style: AppTypography.h1().copyWith(letterSpacing: -0.6),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'Streamlined wholesale FMCG ordering and\n'
                      'reliable inventory management for your retail\n'
                      'business.',
                      style: AppTypography.input(color: AppColors.textSecondary)
                          .copyWith(height: 24 / 16),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.xxl),
                    AppButton(
                      label: 'Login',
                      variant: AppButtonVariant.primaryPill,
                      onPressed: () =>
                          Navigator.of(context).pushNamed(AppRoutes.login),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    AppButton(
                      label: 'Create account',
                      variant: AppButtonVariant.secondaryPill,
                      onPressed: () =>
                          Navigator.of(context).pushNamed(AppRoutes.register),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    AppButton(
                      label: 'Continue as guest',
                      variant: AppButtonVariant.ghostPill,
                      onPressed: () => Navigator.of(context)
                          .pushReplacementNamed(AppRoutes.home, arguments: true),
                    ),
                    const Spacer(),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(17),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        border: Border.all(color: AppColors.borderDefault),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: AppShadows.soft,
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.info_outline,
                            size: 18,
                            color: AppColors.textSecondary,
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Text(
                              'Guests can browse and place an order,\n'
                              'but order history requires an account.',
                              style: AppTypography.bodyRegular()
                                  .copyWith(height: 22.75 / 14),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
