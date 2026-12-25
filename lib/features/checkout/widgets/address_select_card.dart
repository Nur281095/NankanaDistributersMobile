import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';
import '../models/checkout_models.dart';

/// Selectable saved address card (auth delivery step).
class AddressSelectCard extends StatelessWidget {
  const AddressSelectCard({
    super.key,
    required this.address,
    required this.selected,
    required this.onTap,
  });

  final CheckoutAddress address;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppPalette.of(context).surface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.all(selected ? 18 : 17),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected
                  ? AppPalette.of(context).brandDark
                  : AppPalette.of(context).borderDefault,
              width: selected ? 2 : 1,
            ),
            boxShadow: AppShadows.soft,
          ),
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            address.label,
                            style: AppTypography.bodySemibold(
                              color: AppPalette.of(context).textInk,
                            ).copyWith(letterSpacing: 0.28),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (address.isDefault) ...[
                          const SizedBox(width: AppSpacing.sm),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.sm,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.brandPrimary,
                              borderRadius: AppRadius.pillRadius,
                            ),
                            child: Text(
                              'Default',
                              style:
                                  AppTypography.caption(
                                    color: AppColors.splashSubtitle,
                                  ).copyWith(
                                    fontWeight: FontWeight.w500,
                                    letterSpacing: 0.48,
                                  ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      address.attention,
                      style: AppTypography.bodyRegular(
                        color: AppPalette.of(context).textSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    for (final line in address.lines)
                      Text(
                        line,
                        style: AppTypography.bodyRegular(
                          color: AppPalette.of(context).textSecondary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'Contact: ${address.phone}',
                      style: AppTypography.bodyRegular(
                        color: AppPalette.of(context).textSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              if (selected)
                Positioned(
                  right: 0,
                  top: 0,
                  child: Icon(
                    Icons.check_circle,
                    color: AppPalette.of(context).brandDark,
                    size: 22,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
