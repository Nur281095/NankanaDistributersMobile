import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';
import '../../../core/widgets/buttons/app_button.dart';
import '../models/account_models.dart';

/// Saved address card — Figma Phase 7 Address Book.
///
/// The "Default" badge is [Positioned] over the top-right corner rather
/// than inline so the label row keeps its own [Expanded] + ellipsis
/// without the badge ever clipping the address text.
class AddressCard extends StatelessWidget {
  const AddressCard({
    super.key,
    required this.address,
    required this.onEdit,
    this.onDelete,
  });

  final SavedAddress address;
  final VoidCallback onEdit;

  /// Omitted (no delete affordance) for the default address.
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final showDelete = !address.isDefault && onDelete != null;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppPalette.of(context).surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppPalette.of(context).borderDefault),
        boxShadow: AppShadows.soft,
      ),
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.only(right: address.isDefault ? 76 : 0),
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppPalette.of(context).surfaceTint,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.storefront_outlined,
                        size: 18,
                        color: AppPalette.of(context).brandDark,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Text(
                        address.label,
                        style: AppTypography.bodySemibold(
                          color: AppPalette.of(context).textInk,
                        ).copyWith(fontSize: 16, height: 22 / 16),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                address.contactName,
                style: AppTypography.bodySemibold(
                  color: AppPalette.of(context).textInk,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Row(
                children: [
                  Icon(
                    Icons.phone_outlined,
                    size: 14,
                    color: AppPalette.of(context).textSecondary,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Flexible(
                    child: Text(
                      address.phone,
                      style: AppTypography.bodyRegular(
                        color: AppPalette.of(context).textSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppPalette.of(context).pageBackgroundCool,
                  borderRadius: AppRadius.smRadius,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.location_on_outlined,
                      size: 16,
                      color: AppPalette.of(context).textSecondary,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: Text(
                        address.addressBlock,
                        style: AppTypography.bodyRegular(
                          color: AppPalette.of(context).textSecondary,
                        ),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: AppButton(
                      label: 'Edit',
                      icon: Icons.edit_outlined,
                      variant: AppButtonVariant.secondary,
                      onPressed: onEdit,
                    ),
                  ),
                  if (showDelete) ...[
                    const SizedBox(width: AppSpacing.sm),
                    SizedBox(
                      width: AppSpacing.controlHeight,
                      height: AppSpacing.controlHeight,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: AppPalette.of(context).dangerBgSoft,
                          borderRadius: AppRadius.xsRadius,
                          border: Border.all(
                            color: AppPalette.of(context).dangerBorderSoft,
                          ),
                        ),
                        child: IconButton(
                          padding: EdgeInsets.zero,
                          tooltip: 'Delete address',
                          onPressed: onDelete,
                          icon: Icon(
                            Icons.delete_outline,
                            size: 18,
                            color: AppPalette.of(context).danger,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
          if (address.isDefault)
            Positioned(
              top: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.accentOrange,
                  borderRadius: AppRadius.pillRadius,
                ),
                child: Text(
                  'Default',
                  style: AppTypography.caption(
                    color: AppColors.textOnOrange,
                  ).copyWith(fontWeight: FontWeight.w700),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  softWrap: false,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
