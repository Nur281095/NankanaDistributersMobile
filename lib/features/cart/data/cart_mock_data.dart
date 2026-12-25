import '../models/cart_models.dart';

/// Phase 4 mock cart seeds matching Figma filled + stock-error screens.
abstract final class CartMockData {
  /// Matches backend defaults: free at/above this subtotal. The fee itself is 0.
  static const freeDeliveryMinAmount = 1000.0;
  static const deliveryCharges = 0.0;
  static const taxPercent = 0.5;

  static const _home = 'assets/images/home';
  static const _catalog = 'assets/images/catalog';

  static List<CartLine> filledItems() => [
    const CartLine(
      id: 'ci-nido',
      productId: 'nido-fortigrow',
      name: 'Nido Fortigrow Milk Powder, 900g',
      unitPrice: 2450,
      quantity: 1,
      imageAsset: '$_home/product_nido.jpg',
      unitLabel: 'unit',
    ),
    const CartLine(
      id: 'ci-pepsi',
      productId: 'pepsi-15l',
      name: 'Pepsi Cola Regular, 1.5L',
      unitPrice: 170,
      quantity: 12,
      imageAsset: '$_home/product_pepsi.jpg',
      unitLabel: '1.5L',
      availableStock: 23,
      itemsPerCarton: 6,
      packLabel: 'Carton',
    ),
    const CartLine(
      id: 'ci-lipton',
      productId: 'lipton-yellow',
      name: 'Lipton Yellow Label Tea, 950g',
      unitPrice: 1850,
      quantity: 1,
      imageAsset: '$_home/product_lipton.jpg',
      unitLabel: 'unit',
    ),
  ];

  static List<CartLine> stockErrorItems() => [
    const CartLine(
      id: 'ci-sunsilk',
      productId: 'sunsilk-black',
      name: 'Sunsilk Black Shine Shampoo - 650ml',
      unitPrice: 350,
      quantity: 5,
      imageAsset: '$_catalog/product_sunsilk.jpg',
      unitLabel: '650ml',
      sku: 'HUL-SBS-650-12',
      status: CartLineStatus.unavailable,
      itemsPerCarton: 12,
      packLabel: 'Box',
    ),
    const CartLine(
      id: 'ci-surf',
      productId: 'surf-excel-5kg',
      name: 'Surf Excel Matic Top Load - 5kg',
      unitPrice: 1850,
      quantity: 2,
      imageAsset: '$_catalog/product_surf.jpg',
      unitLabel: '5kg',
      sku: 'HUL-SEM-5K',
      status: CartLineStatus.limitedStock,
      availableStock: 2,
    ),
    const CartLine(
      id: 'ci-lux',
      productId: 'lux-soft-touch',
      name: 'Lux Soft Touch Soap Bar - 150g',
      unitPrice: 115,
      quantity: 48,
      imageAsset: '$_catalog/product_lux.jpg',
      unitLabel: '150g',
      sku: 'UL-LST-150-48',
      status: CartLineStatus.ok,
      availableStock: 96,
      itemsPerCarton: 48,
      packLabel: 'Carton',
    ),
  ];
}
