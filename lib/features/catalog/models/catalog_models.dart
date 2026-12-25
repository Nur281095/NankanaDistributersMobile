/// Catalog domain models for Phase 3 (Companies → Brands → Products).
library;

enum CatalogStockState { inStock, lowStock, outOfStock }

class CatalogOffer {
  const CatalogOffer({
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.endDate,
  });

  final String title;
  final String description;
  final String imageUrl;
  final DateTime? endDate;
}

class CatalogCompany {
  const CatalogCompany({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.logoAsset,
    this.fullName,
    this.categoryLabel,
    this.description,
    this.productCount = 0,
    this.isOfficialPartner = true,
  });

  final String id;
  final String name;
  final String subtitle;
  final String logoAsset;
  final String? fullName;
  final String? categoryLabel;
  final String? description;
  final int productCount;
  final bool isOfficialPartner;
}

class CatalogBrand {
  const CatalogBrand({
    required this.id,
    required this.companyId,
    required this.name,
    required this.category,
    required this.logoAsset,
    this.companyName,
  });

  final String id;
  final String companyId;
  final String name;
  final String category;
  final String logoAsset;
  final String? companyName;
}

class CatalogProduct {
  const CatalogProduct({
    required this.id,
    required this.brandId,
    required this.companyId,
    required this.brandName,
    required this.name,
    required this.unit,
    required this.priceLabel,
    required this.imageAsset,
    this.unitPrice = 0,
    this.originalPriceLabel,
    this.discountLabel,
    this.stockState = CatalogStockState.inStock,
    this.stockQuantity = 0,
    this.itemsPerCarton,
    this.packLabel,
    this.sku,
    this.unitDetail,
    this.categoryLabel,
    this.description,
    this.shelfLife,
    this.storage,
    this.origin,
    this.galleryAssets = const [],
    this.bulkDiscountNote,
  });

  final String id;
  final String brandId;
  final String companyId;
  final String brandName;
  final String name;
  final String unit;
  final String priceLabel;
  final double unitPrice;
  final String imageAsset;
  final String? originalPriceLabel;
  final String? discountLabel;
  final CatalogStockState stockState;
  final int stockQuantity;
  final int? itemsPerCarton;
  final String? packLabel;
  final String? sku;
  final String? unitDetail;
  final String? categoryLabel;
  final String? description;
  final String? shelfLife;
  final String? storage;
  final String? origin;
  final List<String> galleryAssets;
  final String? bulkDiscountNote;

  bool get inStock => stockState != CatalogStockState.outOfStock;

  bool get hasPackOption => itemsPerCarton != null && itemsPerCarton! >= 2;

  String get effectivePackLabel {
    final label = packLabel?.trim();
    return label == null || label.isEmpty ? 'Carton' : label;
  }

  List<String> get images =>
      galleryAssets.isEmpty ? [imageAsset] : galleryAssets;
}
