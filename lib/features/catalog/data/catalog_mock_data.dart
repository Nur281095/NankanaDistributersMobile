import '../models/catalog_models.dart';

/// Phase 3 mock catalog — mirrors Figma companies / brands / products.
abstract final class CatalogMockData {
  static const _c = 'assets/images/catalog';

  static const companies = [
    CatalogCompany(
      id: 'nestle',
      name: 'Nestlé Wholesale',
      fullName: 'Nestlé Pakistan',
      subtitle: 'Confectionery, Dairy,…',
      logoAsset: '$_c/company_nestle.png',
      categoryLabel: 'FMCG • Food & Beverage',
      description:
          'Nestlé is the world\'s largest food and beverage company. They have '
          'more than 2000 brands ranging from global icons to local favourites, '
          'and are present in 186 countries worldwide. Authorized distributor '
          'bulk pricing applied.',
      productCount: 245,
    ),
    CatalogCompany(
      id: 'unilever',
      name: 'Unilever Supply',
      fullName: 'Unilever Pakistan',
      subtitle: 'Personal Care, Home Care,…',
      logoAsset: '$_c/company_unilever.png',
      categoryLabel: 'FMCG • Personal Care',
      description:
          'Unilever supplies personal care, home care, and foods brands across '
          'Pakistan. Authorized distributor bulk pricing applied.',
      productCount: 142,
    ),
    CatalogCompany(
      id: 'pepsico',
      name: 'PepsiCo Distribution',
      fullName: 'PepsiCo Pakistan',
      subtitle: 'Beverages, Snacks, Cereals',
      logoAsset: '$_c/company_pepsico.png',
      categoryLabel: 'FMCG • Beverages & Snacks',
      description:
          'PepsiCo distributes beverages, snacks, and cereals for wholesale '
          'partners nationwide.',
      productCount: 98,
    ),
    CatalogCompany(
      id: 'pg',
      name: 'Procter & Gamble',
      fullName: 'Procter & Gamble',
      subtitle: 'Health, Hygiene, Personal…',
      logoAsset: '$_c/company_pg.png',
      categoryLabel: 'FMCG • Health & Hygiene',
      description:
          'P&G supplies health, hygiene, and personal care brands with '
          'authorized distributor pricing.',
      productCount: 76,
    ),
  ];

  static const brands = [
    CatalogBrand(
      id: 'nido',
      companyId: 'nestle',
      name: 'NIDO',
      category: 'Dairy Products',
      logoAsset: '$_c/brand_nido.png',
    ),
    CatalogBrand(
      id: 'maggi',
      companyId: 'nestle',
      name: 'MAGGI',
      category: 'Culinary',
      logoAsset: '$_c/brand_maggi.png',
    ),
    CatalogBrand(
      id: 'milo',
      companyId: 'nestle',
      name: 'MILO',
      category: 'Beverages',
      logoAsset: '$_c/brand_milo.png',
    ),
    CatalogBrand(
      id: 'nescafe',
      companyId: 'nestle',
      name: 'NESCAFÉ',
      category: 'Coffee',
      logoAsset: '$_c/brand_nescafe.png',
    ),
    CatalogBrand(
      id: 'purelife',
      companyId: 'nestle',
      name: 'Pure Life',
      category: 'Water',
      logoAsset: '$_c/brand_purelife.png',
    ),
    CatalogBrand(
      id: 'fruita',
      companyId: 'nestle',
      name: 'Fruita Vitals',
      category: 'Juices',
      logoAsset: '$_c/brand_fruita.png',
    ),
    CatalogBrand(
      id: 'personal-care',
      companyId: 'unilever',
      name: 'Personal Care',
      category: 'Personal Care',
      logoAsset: '$_c/company_unilever.png',
    ),
    CatalogBrand(
      id: 'home-care',
      companyId: 'unilever',
      name: 'Home Care',
      category: 'Home Care',
      logoAsset: '$_c/company_unilever.png',
    ),
  ];

  static const products = [
    CatalogProduct(
      id: 'lux',
      brandId: 'personal-care',
      companyId: 'unilever',
      brandName: 'UNILEVER',
      name: 'Lux Beauty Soap Soft Touch Mega',
      unit: '140g',
      priceLabel: '₨ 125',
      imageAsset: '$_c/product_lux.jpg',
      stockState: CatalogStockState.inStock,
      stockQuantity: 60,
      itemsPerCarton: 12,
      packLabel: 'Carton',
      categoryLabel: 'Pantry Essentials',
      sku: 'UL-LUX-140-12',
      unitDetail: '140g',
      description:
          'Lux Beauty Soft Touch Mega soap carton for wholesale retail. '
          'Gentle formula suited for everyday personal care assortments.',
      shelfLife: '24 Months',
      storage: 'Cool, dry place',
      origin: 'Domestic',
    ),
    CatalogProduct(
      id: 'surf',
      brandId: 'home-care',
      companyId: 'unilever',
      brandName: 'UNILEVER',
      name: 'Surf Excel Matic Liquid Detergent',
      unit: '1.02L',
      priceLabel: '₨ 890',
      originalPriceLabel: '₨ 1,050',
      discountLabel: '15% OFF',
      imageAsset: '$_c/product_surf.jpg',
      stockState: CatalogStockState.inStock,
      categoryLabel: 'Home Care',
      sku: 'UL-SURF-102',
      unitDetail: 'Bottle (1.02L)',
      description:
          'Surf Excel Matic liquid detergent for front-load and top-load '
          'machines. Bulk wholesale pricing applied.',
      shelfLife: '18 Months',
      storage: 'Cool, dry place',
      origin: 'Domestic',
    ),
    CatalogProduct(
      id: 'sunsilk',
      brandId: 'personal-care',
      companyId: 'unilever',
      brandName: 'UNILEVER',
      name: 'Sunsilk Black Shine Shampoo',
      unit: '400ml',
      priceLabel: '₨ 480',
      imageAsset: '$_c/product_sunsilk.jpg',
      stockState: CatalogStockState.outOfStock,
      itemsPerCarton: 24,
      packLabel: 'Carton',
      categoryLabel: 'Personal Care',
      sku: 'UL-SUN-400-24',
      unitDetail: '400ml',
      description: 'Sunsilk Black Shine shampoo carton for wholesale partners.',
      shelfLife: '24 Months',
      storage: 'Cool, dry place',
      origin: 'Domestic',
    ),
    CatalogProduct(
      id: 'lipton',
      brandId: 'home-care',
      companyId: 'unilever',
      brandName: 'UNILEVER',
      name: 'Lipton Yellow Label Tea Pouch',
      unit: '950g',
      priceLabel: '₨ 1,400',
      imageAsset: '$_c/product_lipton_bulk.jpg',
      stockState: CatalogStockState.lowStock,
      stockQuantity: 5,
      itemsPerCarton: 6,
      packLabel: 'Carton',
      categoryLabel: 'Beverages',
      sku: 'UL-LIP-950-6',
      unitDetail: '950g',
      description: 'Lipton Yellow Label tea pouches in wholesale cartons.',
      shelfLife: '18 Months',
      storage: 'Cool, dry place',
      origin: 'Domestic',
    ),
    CatalogProduct(
      id: 'oil',
      brandId: 'personal-care',
      companyId: 'unilever',
      brandName: 'UNILEVER',
      name: 'Premium Sunflower Oil - 5L Jug',
      unit: '5L',
      priceLabel: '\$12.50',
      imageAsset: '$_c/product_oil_detail.jpg',
      galleryAssets: [
        '$_c/product_oil_detail.jpg',
        '$_c/product_oil_gallery2.jpg',
      ],
      stockState: CatalogStockState.inStock,
      stockQuantity: 23,
      itemsPerCarton: 4,
      packLabel: 'Case',
      categoryLabel: 'Pantry Essentials',
      sku: 'FMCG-8832-SF',
      unitDetail: '5L jug',
      bulkDiscountNote: 'Bulk Volume Discount Applied',
      description:
          'High-quality, refined sunflower oil perfect for commercial frying, '
          'baking, and general culinary use. Naturally cholesterol-free and '
          'rich in Vitamin E. Sold in durable 5-liter jugs designed for easy '
          'pouring and minimal waste in high-volume kitchens.',
      shelfLife: '12 Months',
      storage: 'Cool, dry place',
      origin: 'Domestic',
    ),
    CatalogProduct(
      id: 'rice',
      brandId: 'nido',
      companyId: 'nestle',
      brandName: 'NANKANA',
      name: 'Premium Basmati Rice - 50kg Sack',
      unit: '50kg',
      priceLabel: '\$45.00',
      imageAsset: '$_c/product_rice.jpg',
      stockState: CatalogStockState.inStock,
      categoryLabel: 'Pantry',
      sku: 'NK-RICE-50',
      unitDetail: 'Sack (50kg)',
      description:
          'Premium basmati rice sack for wholesale kitchens and retail.',
      shelfLife: '12 Months',
      storage: 'Cool, dry place',
      origin: 'Domestic',
    ),
    CatalogProduct(
      id: 'oil-jug',
      brandId: 'nido',
      companyId: 'nestle',
      brandName: 'NANKANA',
      name: 'Sunflower Cooking Oil - 5L Jug',
      unit: '5L',
      priceLabel: '\$12.50',
      imageAsset: '$_c/product_oil_detail.jpg',
      stockState: CatalogStockState.lowStock,
      categoryLabel: 'Pantry',
      sku: 'NK-OIL-5L',
      unitDetail: 'Jug (5L)',
      description: 'Sunflower cooking oil jug for everyday wholesale orders.',
      shelfLife: '12 Months',
      storage: 'Cool, dry place',
      origin: 'Domestic',
    ),
    CatalogProduct(
      id: 'detergent',
      brandId: 'home-care',
      companyId: 'unilever',
      brandName: 'UNILEVER',
      name: 'Bulk Laundry Detergent - 10kg Box',
      unit: '10kg',
      priceLabel: '\$22.00',
      imageAsset: '$_c/product_detergent.jpg',
      stockState: CatalogStockState.inStock,
      categoryLabel: 'Home Care',
      sku: 'UL-DET-10',
      unitDetail: 'Box (10kg)',
      description: 'Bulk laundry detergent for high-volume wholesale partners.',
      shelfLife: '24 Months',
      storage: 'Cool, dry place',
      origin: 'Domestic',
    ),
  ];

  static const recentSearches = [
    'Bulk Rice 50kg',
    'Cooking Oil 5L',
    'Wholesale Sugar',
  ];

  static const suggestedCategories = ['Beverages', 'Snacks', 'Personal Care'];

  static CatalogCompany? companyById(String id) {
    for (final c in companies) {
      if (c.id == id) return c;
    }
    return null;
  }

  static CatalogBrand? brandById(String id) {
    for (final b in brands) {
      if (b.id == id) return b;
    }
    return null;
  }

  static CatalogProduct? productById(String id) {
    for (final p in products) {
      if (p.id == id) return p;
    }
    return null;
  }

  static List<CatalogBrand> brandsForCompany(String companyId) =>
      brands.where((b) => b.companyId == companyId).toList();

  static List<CatalogProduct> productsForBrand(String brandId) =>
      products.where((p) => p.brandId == brandId).toList();

  static List<CatalogProduct> productsForCompany(String companyId) =>
      products.where((p) => p.companyId == companyId).toList();

  static List<CatalogProduct> suggestedProducts() =>
      products.where((p) => p.inStock).take(4).toList();

  static List<CatalogProduct> search(String query) {
    final q = query.trim().toLowerCase();
    if (q.length < 2) return const [];
    return products
        .where(
          (p) =>
              p.name.toLowerCase().contains(q) ||
              p.brandName.toLowerCase().contains(q) ||
              (p.sku?.toLowerCase().contains(q) ?? false) ||
              p.unit.toLowerCase().contains(q),
        )
        .toList();
  }
}
