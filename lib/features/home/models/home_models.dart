/// CMS-style home feed models matching `GET /api/v1/home` section templates.
enum HomeSectionType { slider, promoSlider, banner, productCollection }

enum HomeLinkType { product, brand, company, offer, url }

class HomeLink {
  const HomeLink({required this.type, required this.value, this.label});

  final HomeLinkType type;
  final String value;
  final String? label;
}

class HomeSlide {
  const HomeSlide({
    required this.imageAsset,
    this.id,
    this.title,
    this.subtitle,
    this.link,
  });

  final String imageAsset;
  final int? id;
  final String? title;
  final String? subtitle;
  final HomeLink? link;
}

class HomeProduct {
  const HomeProduct({
    required this.id,
    required this.brand,
    required this.name,
    required this.unit,
    required this.priceLabel,
    required this.imageAsset,
    this.unitPrice = 0,
    this.originalPriceLabel,
    this.discountLabel,
    this.sku,
    this.category,
    this.msrpLabel,
    this.locked = false,
    this.inStock = true,
    this.stockQuantity,
    this.itemsPerCarton,
    this.packLabel,
    this.brandId,
    this.companyId,
  });

  final String id;
  final String brand;
  final String name;
  final String unit;
  final String priceLabel;

  /// Network URL or asset path.
  final String imageAsset;

  /// Numeric price for cart (sale ?? regular).
  final double unitPrice;
  final String? originalPriceLabel;
  final String? discountLabel;
  final String? sku;
  final String? category;
  final String? msrpLabel;
  final bool locked;
  final bool inStock;
  final int? stockQuantity;
  final int? itemsPerCarton;
  final String? packLabel;
  final int? brandId;
  final int? companyId;

  bool get hasPackOption => itemsPerCarton != null && itemsPerCarton! >= 2;

  String get effectivePackLabel {
    final label = packLabel?.trim();
    return label == null || label.isEmpty ? 'Carton' : label;
  }
}

class HomeCategoryTile {
  const HomeCategoryTile({
    required this.title,
    required this.imageAsset,
    this.tall = false,
  });

  final String title;
  final String imageAsset;
  final bool tall;
}

class HomeSection {
  const HomeSection({
    required this.type,
    this.id,
    this.title,
    this.subtitle,
    this.seeAllLabel,
    this.slides = const [],
    this.bannerAsset,
    this.bannerLink,
    this.products = const [],
    this.autoplay = true,
    this.intervalMs = 4000,
    this.orderRevision,
    this.hasOrderOverride = false,
  });

  final HomeSectionType type;
  final int? id;
  final String? title;
  final String? subtitle;
  final String? seeAllLabel;
  final List<HomeSlide> slides;
  final String? bannerAsset;
  final HomeLink? bannerLink;
  final List<HomeProduct> products;
  final bool autoplay;
  final int intervalMs;
  final String? orderRevision;
  final bool hasOrderOverride;
}

enum HomeFeedState { loading, populated, empty, error }
