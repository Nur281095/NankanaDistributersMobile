import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';
import '../models/checkout_models.dart';

/// "Use points" card on the review step. A null [onChanged] disables it.
class UsePointsSection extends StatelessWidget {
  const UsePointsSection({
    super.key,
    required this.loyalty,
    required this.choice,
    required this.onChanged,
  });

  final CheckoutLoyalty loyalty;
  final RedeemChoice choice;
  final ValueChanged<RedeemChoice>? onChanged;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final note = AppTypography.caption(color: palette.textSecondary);
    final affordable = loyalty.gifts.where((g) => g.affordable).toList();
    final canDiscount = !loyalty.belowMinimum && loyalty.maxDiscountPoints > 0;
    final canGift = !loyalty.belowMinimum && affordable.isNotEmpty;
    final reason = loyalty.belowMinimum
        ? 'You need at least ${loyalty.minRedeem} points to use points.'
        : affordable.isEmpty
        ? 'No free gift is available for your points yet.'
        : null;

    Widget option(
      String label,
      RedeemType type,
      bool available,
      RedeemChoice Function() value,
    ) {
      final selected = choice.type == type;
      return ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: onChanged == null || !available
            ? null
            : (_) {
                if (!selected) onChanged!(value());
              },
      );
    }

    return Material(
      color: palette.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: palette.borderDefault),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Use points',
              style: AppTypography.bodySemibold(color: palette.textInk),
            ),
            Text('Balance: ${loyalty.balance} points', style: note),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              children: [
                option(
                  'None',
                  RedeemType.none,
                  true,
                  () => const RedeemChoice.none(),
                ),
                option(
                  'Bill discount',
                  RedeemType.discount,
                  canDiscount,
                  () => RedeemChoice.discount(loyalty.maxDiscountPoints),
                ),
                option(
                  'Free gift',
                  RedeemType.gift,
                  canGift,
                  () => RedeemChoice.gift(affordable.first.id),
                ),
              ],
            ),
            if (reason != null) Text(reason, style: note),
            if (choice.type == RedeemType.discount)
              Text('Using ${choice.points} points', style: note),
            if (choice.type == RedeemType.gift)
              for (final gift in loyalty.gifts)
                InkWell(
                  onTap:
                      onChanged == null ||
                          !gift.affordable ||
                          gift.id == choice.rewardId
                      ? null
                      : () => onChanged!(RedeemChoice.gift(gift.id)),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.sm,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          gift.id == choice.rewardId
                              ? Icons.radio_button_checked
                              : Icons.radio_button_unchecked,
                          size: 20,
                          color: gift.affordable
                              ? palette.brandDark
                              : palette.textTertiary,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            gift.name,
                            style: AppTypography.bodyRegular(
                              color: gift.affordable
                                  ? palette.textInk
                                  : palette.textTertiary,
                            ),
                          ),
                        ),
                        Text('${gift.points} points', style: note),
                      ],
                    ),
                  ),
                ),
            if (loyalty.willEarn > 0) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                'You will earn ${loyalty.willEarn} points',
                style: AppTypography.bodySemibold(color: palette.brandDark),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
