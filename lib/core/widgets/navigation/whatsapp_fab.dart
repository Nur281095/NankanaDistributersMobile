import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_shadows.dart';
import '../../theme/app_spacing.dart';

/// Floating "chat on WhatsApp" support button, anchored above the bottom
/// nav bar on every screen that has one.
class WhatsAppFab extends StatelessWidget {
  const WhatsAppFab({super.key, this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.whatsapp,
        shape: BoxShape.circle,
        boxShadow: AppShadows.fab,
      ),
      child: SizedBox(
        width: AppSpacing.fabSize,
        height: AppSpacing.fabSize,
        child: Material(
          color: Colors.transparent,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: const Icon(Icons.chat, color: Colors.white, size: 24),
          ),
        ),
      ),
    );
  }
}
