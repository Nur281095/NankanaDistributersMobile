import '../models/home_models.dart';

/// Phase 2 mock CMS feed — mirrors Figma `1:669` content.
abstract final class HomeMockData {
  static const hero = 'assets/images/home/hero_slide.jpg';
  static const promo = 'assets/images/home/promo_banner.jpg';
  static const emptyIllustration = 'assets/images/home/empty_inventory.jpg';
  static const categorySnacks = 'assets/images/home/category_snacks.jpg';
  static const categoryPantry = 'assets/images/home/category_pantry.jpg';

  static List<HomeSection> populatedSections() => [
    const HomeSection(
      type: HomeSectionType.slider,
      slides: [
        HomeSlide(imageAsset: hero),
        HomeSlide(imageAsset: hero),
        HomeSlide(imageAsset: hero),
      ],
    ),
    HomeSection(
      type: HomeSectionType.productCollection,
      title: 'Top Brands',
      seeAllLabel: 'See all',
      products: topBrands,
    ),
    const HomeSection(type: HomeSectionType.banner, bannerAsset: promo),
    HomeSection(
      type: HomeSectionType.productCollection,
      title: 'New Arrivals',
      products: newArrivals,
    ),
  ];

  static const topBrands = [
    HomeProduct(
      id: '1',
      brand: 'Nestle',
      name: 'Nido Fortigrow Milk Powder',
      unit: '900g',
      priceLabel: 'Rs 2,450',
      originalPriceLabel: 'Rs 2,720',
      discountLabel: '-10%',
      imageAsset: 'assets/images/home/product_nido.jpg',
    ),
    HomeProduct(
      id: '2',
      brand: 'PepsiCo',
      name: 'Pepsi Cola Regular PET',
      unit: '1.5L',
      priceLabel: 'Rs 170',
      imageAsset: 'assets/images/home/product_pepsi.jpg',
      stockQuantity: 23,
      itemsPerCarton: 6,
      packLabel: 'Carton',
    ),
    HomeProduct(
      id: '1b',
      brand: 'Unilever',
      name: 'Lipton Yellow Label Tea',
      unit: '950g',
      priceLabel: 'Rs 1,850',
      imageAsset: 'assets/images/home/product_lipton.jpg',
    ),
    HomeProduct(
      id: '1c',
      brand: 'Reckitt',
      name: 'Dettol Multipurpose Cleaner',
      unit: '500ml',
      priceLabel: 'Rs 450',
      imageAsset: 'assets/images/home/product_dettol.jpg',
    ),
  ];

  static const newArrivals = [
    HomeProduct(
      id: '3',
      brand: 'Unilever',
      name: 'Lipton Yellow Label Tea',
      unit: '950g',
      priceLabel: 'Rs 1,850',
      imageAsset: 'assets/images/home/product_lipton.jpg',
    ),
    HomeProduct(
      id: '4',
      brand: 'Reckitt',
      name: 'Dettol Multipurpose Cleaner',
      unit: '500ml',
      priceLabel: 'Rs 450',
      imageAsset: 'assets/images/home/product_dettol.jpg',
    ),
    HomeProduct(
      id: '4b',
      brand: 'Nestle',
      name: 'Nido Fortigrow Milk Powder',
      unit: '900g',
      priceLabel: 'Rs 2,450',
      originalPriceLabel: 'Rs 2,720',
      discountLabel: '-10%',
      imageAsset: 'assets/images/home/product_nido.jpg',
    ),
    HomeProduct(
      id: '4c',
      brand: 'PepsiCo',
      name: 'Pepsi Cola Regular PET',
      unit: '1.5L',
      priceLabel: 'Rs 170',
      imageAsset: 'assets/images/home/product_pepsi.jpg',
      stockQuantity: 23,
      itemsPerCarton: 6,
      packLabel: 'Carton',
    ),
  ];

  static const guestCategories = [
    HomeCategoryTile(
      title: 'Snacks & Confectionery',
      imageAsset: categorySnacks,
    ),
    HomeCategoryTile(title: 'Pantry Staples', imageAsset: categoryPantry),
  ];

  static const guestTrending = [
    HomeProduct(
      id: 'g1',
      brand: 'Beverages',
      name: 'Premium Spring Water',
      unit: '500ml',
      priceLabel: '',
      imageAsset: 'assets/images/home/guest_water.jpg',
      sku: 'BW-1029',
      category: 'Beverages',
      msrpLabel: '\$18.99',
      locked: true,
      itemsPerCarton: 24,
      packLabel: 'Case',
    ),
    HomeProduct(
      id: 'g2',
      brand: 'Energy',
      name: 'Max Energy Drink',
      unit: '250ml',
      priceLabel: '',
      imageAsset: 'assets/images/home/guest_energy.jpg',
      sku: 'ED-4401',
      category: 'Energy',
      msrpLabel: '\$32.50',
      locked: true,
      itemsPerCarton: 24,
      packLabel: 'Case',
    ),
  ];
}
