import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';
import '../../../core/widgets/media/app_image.dart';
import '../models/catalog_models.dart';

/// Company list row — logo, name, subtitle, chevron (Figma `1:1147`).
class CompanyRow extends StatelessWidget {
  const CompanyRow({super.key, required this.company, this.onTap});

  final CatalogCompany company;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppPalette.of(context).surface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Ink(
          decoration: BoxDecoration(
            color: AppPalette.of(context).surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppPalette.of(context).borderDefault),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0D000000),
                offset: Offset(0, 1),
                blurRadius: 1,
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(17),
            child: Row(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: AppPalette.of(context).surfaceReadonly,
                    borderRadius: AppRadius.smRadius,
                    border: Border.all(
                      color: AppPalette.of(context).borderDefault,
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: AppImage(
                    company.logoAsset,
                    fit: BoxFit.cover,
                    width: 64,
                    height: 64,
                    placeholder: Icon(
                      Icons.business,
                      color: AppPalette.of(context).textTertiary,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.lg),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        company.name,
                        style: AppTypography.h4(
                          color: AppPalette.of(context).textInk,
                        ),
                      ),
                      Text(
                        company.subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.bodyRegular(
                          color: AppPalette.of(context).textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right,
                  color: AppPalette.of(context).textTertiary,
                  size: 22,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
