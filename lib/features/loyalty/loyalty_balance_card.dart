import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/app_routes.dart';
import '../../core/theme/theme.dart';
import 'providers.dart';

/// Home balance card, or the verification prompt for an unverified shop.
/// Takes no space otherwise, including while loading and on errors.
class LoyaltyBalanceCard extends ConsumerWidget {
  const LoyaltyBalanceCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(loyaltyProvider).value;
    if (summary == null || !(summary.isActive || summary.needsVerification)) {
      return const SizedBox.shrink();
    }
    final active = summary.isActive;
    return Material(
      color: AppPalette.of(context).surface,
      child: ListTile(
        leading: const Icon(Icons.card_giftcard_outlined),
        title: Text(
          active
              ? '${summary.balance} points'
              : 'Verify your shop to earn points',
        ),
        subtitle: active ? const Text('View rewards') : null,
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.of(context).pushNamed(
          active ? AppRoutes.rewards : AppRoutes.shopVerification,
        ),
      ),
    );
  }
}
