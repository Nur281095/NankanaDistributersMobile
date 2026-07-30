import 'package:flutter/material.dart';

import '../../app/app_routes.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/navigation/app_top_bar.dart';
import 'data/catalog_mock_data.dart';
import 'widgets/brand_grid_card.dart';

/// Company detail + brands grid (Figma `1:1246`).
class CompanyBrandsScreen extends StatelessWidget {
  const CompanyBrandsScreen({super.key, required this.companyId});

  final String companyId;

  @override
  Widget build(BuildContext context) {
    final company = CatalogMockData.companyById(companyId);
    if (company == null) {
      return Scaffold(
        appBar: const AppBackTopBar(title: 'Company'),
        body: Center(
          child: Text('Company not found', style: AppTypography.bodyRegular()),
        ),
      );
    }

    final brands = CatalogMockData.brandsForCompany(companyId);

    return Scaffold(
      backgroundColor: AppColors.pageBackgroundCool,
      appBar: AppBackTopBar(title: company.name.split(' ').first),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.xxl,
        ),
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.borderDefault),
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
              child: Column(
                children: [
                  Container(
                    width: 96,
                    height: 96,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceReadonly,
                      borderRadius: AppRadius.smRadius,
                      border: Border.all(color: const Color(0xFFE0E3E4)),
                    ),
                    padding: const EdgeInsets.all(9),
                    child: Image.asset(
                      company.logoAsset,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) => const Icon(
                        Icons.business,
                        color: AppColors.textTertiary,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    company.fullName ?? company.name,
                    textAlign: TextAlign.center,
                    style: AppTypography.h1(color: AppColors.textInk),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    company.categoryLabel ?? company.subtitle,
                    textAlign: TextAlign.center,
                    style: AppTypography.bodySemibold(
                      color: AppColors.textSecondary,
                    ).copyWith(letterSpacing: 0.28),
                  ),
                  if (company.description != null) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      company.description!,
                      textAlign: TextAlign.center,
                      style: AppTypography.bodyRegular(),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.sm + 8),
                  Wrap(
                    spacing: 4,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: [
                      if (company.isOfficialPartner)
                        _Chip(
                          icon: Icons.verified,
                          label: 'Official Partner',
                          filled: true,
                        ),
                      _Chip(
                        icon: Icons.inventory_2_outlined,
                        label: '${company.productCount} Products Active',
                        filled: false,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Available Brands',
                  style: AppTypography.h4(color: AppColors.textInk).copyWith(
                    fontSize: 20,
                    height: 28 / 20,
                  ),
                ),
              ),
              Text(
                'Showing ${brands.length} brands',
                style: AppTypography.bodyRegular(),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          if (brands.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
              child: Text(
                'No brands for this company',
                textAlign: TextAlign.center,
                style: AppTypography.bodyRegular(),
              ),
            )
          else
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: brands.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
                childAspectRatio: 0.95,
              ),
              itemBuilder: (context, index) {
                final brand = brands[index];
                return BrandGridCard(
                  brand: brand,
                  onTap: () => Navigator.of(context).pushNamed(
                    AppRoutes.brandProducts,
                    arguments: {
                      'brandId': brand.id,
                      'companyId': company.id,
                    },
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.icon,
    required this.label,
    required this.filled,
  });

  final IconData icon;
  final String label;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: filled
            ? AppColors.brandPrimary.withValues(alpha: 0.1)
            : const Color(0xFFE6E9EA),
        borderRadius: AppRadius.pillRadius,
        border: Border.all(
          color: filled
              ? AppColors.brandPrimary.withValues(alpha: 0.2)
              : AppColors.borderDefault,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 14,
              color: filled ? AppColors.brandPrimary : AppColors.textSecondary,
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: AppTypography.caption(
                color: filled ? AppColors.brandPrimary : AppColors.textSecondary,
              ).copyWith(fontWeight: FontWeight.w500, letterSpacing: 0.48),
            ),
          ],
        ),
      ),
    );
  }
}
