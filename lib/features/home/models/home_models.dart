/// CMS-style home feed models matching `GET /home` section templates.
enum HomeSectionType { slider, banner, productCollection }

class HomeSlide {
  const HomeSlide({
    required this.imageAsset,
    this.title,
    this.subtitle,
  });

  final String imageAsset;
  final String? title;
  final String? subtitle;
}

class HomeProduct {
  const HomeProduct({
    required this.id,
    required this.brand,
    required this.name,
    required this.unit,
    required this.priceLabel,
    required this.imageAsset,
    this.originalPriceLabel,
    this.discountLabel,
    this.sku,
    this.category,
    this.msrpLabel,
    this.locked = false,
  });

  final String id;
  final String brand;
  final String name;
  final String unit;
  final String priceLabel;
  final String imageAsset;
  final String? originalPriceLabel;
  final String? discountLabel;
  final String? sku;
  final String? category;
  final String? msrpLabel;
  final bool locked;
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
    this.title,
    this.seeAllLabel,
    this.slides = const [],
    this.bannerAsset,
    this.products = const [],
  });

  final HomeSectionType type;
  final String? title;
  final String? seeAllLabel;
  final List<HomeSlide> slides;
  final String? bannerAsset;
  final List<HomeProduct> products;
}

enum HomeFeedState { loading, populated, empty }
