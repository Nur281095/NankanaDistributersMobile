import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/app_routes.dart';
import '../../core/settings/app_settings_controller.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/buttons/app_button.dart';

/// Welcome & Guest Entry — Figma `1:252`.
class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final verificationRequired =
        ref.watch(appSettingsProvider)?.shopVerificationRequired == true;
    return Scaffold(
      backgroundColor: AppPalette.of(context).pageBackgroundCool,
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
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        AppPalette.of(
                          context,
                        ).pageBackgroundCool.withValues(alpha: 0),
                        AppPalette.of(
                          context,
                        ).pageBackgroundCool.withValues(alpha: 0.4),
                        AppPalette.of(context).pageBackgroundCool,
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
                      color: AppPalette.of(context).pageBackgroundCool,
                      borderRadius: AppRadius.smRadius,
                      boxShadow: AppShadows.soft,
                    ),
                    child: Icon(
                      Icons.inventory_2_outlined,
                      size: 20,
                      color: AppPalette.of(context).brandPrimary,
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
                decoration: BoxDecoration(
                  color: AppPalette.of(context).pageBackgroundCool,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                  boxShadow: [
                    BoxShadow(
                      color: Color(0x0D000000),
                      offset: Offset(0, -4),
                      blurRadius: 12,
                    ),
                  ],
                ),
                child: SafeArea(
                  top: false,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
                    child: Column(
                      children: [
                        Text(
                          'Al Basit Traders',
                          style: AppTypography.h1(
                            color: AppPalette.of(context).brandDark,
                          ).copyWith(letterSpacing: -0.6),
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          'Streamlined wholesale FMCG ordering and '
                          'reliable inventory management for your retail '
                          'business.',
                          style: AppTypography.input(
                            color: AppPalette.of(context).textSecondary,
                          ).copyWith(height: 24 / 16),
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
                          onPressed: () => Navigator.of(
                            context,
                          ).pushNamed(AppRoutes.register),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        AppButton(
                          label: 'Continue as guest',
                          variant: AppButtonVariant.ghostPill,
                          onPressed: () =>
                              Navigator.of(context).pushReplacementNamed(
                                AppRoutes.home,
                                arguments: true,
                              ),
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(17),
                          decoration: BoxDecoration(
                            color: AppPalette.of(context).surface,
                            border: Border.all(
                              color: AppPalette.of(context).borderDefault,
                            ),
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: AppShadows.soft,
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.info_outline,
                                size: 18,
                                color: AppPalette.of(context).textSecondary,
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: Text(
                                  verificationRequired
                                      ? 'Guests can browse. Ordering needs an '
                                            'account with a verified shop.'
                                      : 'Guests can browse. Create an account to '
                                            'keep your order history.',
                                  style: AppTypography.bodyRegular(
                                    color: AppPalette.of(context).textSecondary,
                                  ).copyWith(height: 22.75 / 14),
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
            ),
          ),
        ],
      ),
    );
  }
}
