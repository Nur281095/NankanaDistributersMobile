import 'package:flutter/material.dart';

import '../../app/app_routes.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/buttons/app_button.dart';

/// Session Expired State — Figma `4:561`.
class SessionExpiredScreen extends StatelessWidget {
  const SessionExpiredScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.pageBackgroundCool,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Column(
            children: [
              const Spacer(),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.95),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: const Color(0xFFE0E3E4).withValues(alpha: 0.5),
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x0D000000),
                      offset: Offset(0, 4),
                      blurRadius: 24,
                      spreadRadius: -4,
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Container(
                      width: 96,
                      height: 96,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE6E9EA),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.accentOrangeAlt.withValues(alpha: 0.2),
                            blurRadius: 0,
                            spreadRadius: 0,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.lock_clock,
                        size: 40,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    Text(
                      'Your session has expired',
                      style: AppTypography.h1(color: AppColors.textInk),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'For your security, you have been\n'
                      'logged out. Please sign in again to\n'
                      'continue managing your wholesale\n'
                      'orders.',
                      style: AppTypography.input(color: AppColors.textSecondary)
                          .copyWith(height: 24 / 16),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.xxl),
                    AppButton(
                      label: 'Sign In Again',
                      icon: Icons.login,
                      variant: AppButtonVariant.brandFilled,
                      onPressed: () => Navigator.of(context)
                          .pushNamedAndRemoveUntil(AppRoutes.login, (_) => false),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    AppButton(
                      label: 'Return to Home',
                      variant: AppButtonVariant.secondary,
                      onPressed: () => Navigator.of(context)
                          .pushNamedAndRemoveUntil(
                            AppRoutes.home,
                            (_) => false,
                            arguments: true,
                          ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.headset_mic_outlined, size: 14, color: AppColors.textTertiary),
                  const SizedBox(width: 4),
                  Text('Need assistance?', style: AppTypography.caption(color: AppColors.textTertiary)),
                  const SizedBox(width: 4),
                  Text(
                    'Contact Support',
                    style: AppTypography.bodySemibold(color: AppColors.brandDark),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Nankana Distributors System',
                style: AppTypography.caption(color: const Color(0xFFC5C7C5)),
              ),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}
