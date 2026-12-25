import 'package:flutter/material.dart';

import '../../app/app_routes.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/buttons/app_button.dart';
import '../../core/widgets/feedback/app_toast.dart';

/// Offline Bootstrap Failure — Figma `1:301`.
class OfflineBootstrapScreen extends StatelessWidget {
  const OfflineBootstrapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppPalette.of(context).pageBackgroundCool,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final imageHeight = (constraints.maxHeight * 0.28).clamp(
              120.0,
              220.0,
            );
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset(
                      'assets/images/offline_illustration.jpg',
                      height: imageHeight,
                      fit: BoxFit.contain,
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    Text(
                      'Unable to connect',
                      style: AppTypography.h1(
                        color: AppPalette.of(context).brandPrimary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      "We couldn't load the required information. "
                      'Please check your internet connection and try again.',
                      style: AppTypography.input(
                        color: AppPalette.of(context).textSecondary,
                      ).copyWith(height: 24 / 16),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.xxl),
                    AppButton(
                      label: 'Retry',
                      icon: Icons.refresh,
                      variant: AppButtonVariant.primaryPill,
                      onPressed: () => Navigator.of(
                        context,
                      ).pushReplacementNamed(AppRoutes.splash),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    AppButton(
                      label: 'Network Troubleshooting',
                      variant: AppButtonVariant.ghostPill,
                      onPressed: () {
                        AppToast.warning(
                          context,
                          title: 'Network settings',
                          message:
                              'Open device network settings (placeholder).',
                        );
                      },
                    ),
                    const SizedBox(height: AppSpacing.lg),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
