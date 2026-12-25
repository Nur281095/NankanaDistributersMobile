import 'package:flutter/material.dart';

import '../../app/app_routes.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/buttons/app_button.dart';
import '../../core/widgets/feedback/app_toast.dart';
import '../../core/widgets/navigation/app_top_bar.dart';

/// Offer coming-soon placeholder (Figma `4:533`).
class OfferPlaceholderScreen extends StatelessWidget {
  const OfferPlaceholderScreen({
    super.key,
    this.title = 'Ramadan Wholesale Mega Deal',
  });

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppPalette.of(context).pageBackgroundCool,
      appBar: AppBackTopBar(title: title),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            const SizedBox(height: AppSpacing.xl),
            AspectRatio(
              aspectRatio: 4 / 3,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: AppPalette.of(context).surfaceReadonly,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppPalette.of(context).borderDefault,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  child: Image.asset(
                    'assets/images/catalog/offer_placeholder.jpg',
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Center(
                      child: Icon(
                        Icons.local_offer_outlined,
                        size: 48,
                        color: AppPalette.of(context).textTertiary,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),
            Text(
              'Offer Not Yet Available',
              textAlign: TextAlign.center,
              style: AppTypography.h1(color: AppPalette.of(context).textInk),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'This offer isn’t available in the app yet. We are preparing the '
              'wholesale catalog for the Ramadan season. Details coming soon.',
              textAlign: TextAlign.center,
              style: AppTypography.input(
                color: AppPalette.of(context).textSecondary,
              ).copyWith(height: 24 / 16),
            ),
            const SizedBox(height: AppSpacing.xxl),
            AppButton(
              label: 'Browse Catalog',
              variant: AppButtonVariant.brandFilled,
              icon: Icons.storefront_outlined,
              onPressed: () {
                final nav = Navigator.of(context);
                nav.popUntil(
                  (route) =>
                      route.settings.name == AppRoutes.home || route.isFirst,
                );
              },
            ),
            const SizedBox(height: AppSpacing.lg),
            AppButton(
              label: 'Contact Support on WhatsApp',
              variant: AppButtonVariant.secondary,
              icon: Icons.headset_mic_outlined,
              onPressed: () => AppToast.success(
                context,
                title: 'WhatsApp support',
                message: 'Opens support chat when settings are wired.',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
