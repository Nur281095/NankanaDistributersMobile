import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';
import '../../../core/widgets/media/app_image.dart';
import '../models/catalog_models.dart';

/// Brand tile in the 2-column company brands grid — full-bleed image +
/// bottom gradient with title/subtitle overlay.
class BrandGridCard extends StatelessWidget {
  const BrandGridCard({super.key, required this.brand, this.onTap});

  final CatalogBrand brand;
  final VoidCallback? onTap;

  static const _radius = BorderRadius.all(Radius.circular(12));

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppPalette.of(context).surfaceReadonly,
      borderRadius: _radius,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        borderRadius: _radius,
        onTap: onTap,
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: _radius,
            border: Border.all(color: AppPalette.of(context).borderDefault),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              AppImage(
                brand.logoAsset,
                fit: BoxFit.cover,
                placeholder: ColoredBox(
                  color: AppPalette.of(context).surfaceReadonly,
                  child: Center(
                    child: Icon(
                      Icons.branding_watermark_outlined,
                      color: AppPalette.of(context).textTertiary,
                    ),
                  ),
                ),
              ),
              const Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: 72,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [
                        Color(0xE6000000), // darker black ~90%
                        Color(0x00000000), // clear
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                left: AppSpacing.sm,
                right: AppSpacing.sm,
                bottom: AppSpacing.sm,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            brand.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.bodySemibold(
                              color: Colors.white,
                            ).copyWith(height: 1.15),
                          ),
                          Text(
                            brand.category,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.caption(
                              color: Colors.white.withValues(alpha: 0.85),
                            ).copyWith(height: 1.15),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.chevron_right,
                      size: 16,
                      color: Colors.white.withValues(alpha: 0.85),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
