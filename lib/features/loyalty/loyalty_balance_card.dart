import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/app_routes.dart';
import '../../core/theme/theme.dart';
import 'providers.dart';

/// Home balance card, or the verification prompt for an unverified shop, which
/// includes its balance when it has points.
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
    final showBalance = active || summary.balance > 0;
    return Material(
      color: AppPalette.of(context).surface,
      child: ListTile(
        leading: const Icon(Icons.card_giftcard_outlined),
        title: Text(
          showBalance
              ? '${summary.balance} points'
              : 'Verify your shop to earn points',
        ),
        subtitle: showBalance
            ? Text(active ? 'View rewards' : 'Verify your shop to use them')
            : null,
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.of(
          context,
        ).pushNamed(active ? AppRoutes.rewards : AppRoutes.shopVerification),
      ),
    );
  }
}
