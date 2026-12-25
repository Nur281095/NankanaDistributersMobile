import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nankana_distributers_mobile/app/app_router.dart';
import 'package:nankana_distributers_mobile/core/network/api_response.dart';
import 'package:nankana_distributers_mobile/core/theme/theme.dart';
import 'package:nankana_distributers_mobile/core/widgets/navigation/app_bottom_nav_bar.dart';
import 'package:nankana_distributers_mobile/features/cart/cart_controller.dart';
import 'package:nankana_distributers_mobile/features/cart/cart_screen.dart';
import 'package:nankana_distributers_mobile/features/cart/widgets/product_quantity_sheet.dart';
import 'package:nankana_distributers_mobile/features/catalog/data/catalog_api.dart';
import 'package:nankana_distributers_mobile/features/catalog/data/catalog_providers.dart';
import 'package:nankana_distributers_mobile/features/catalog/models/catalog_models.dart';
import 'package:nankana_distributers_mobile/features/home/data/home_feed_controller.dart';
import 'package:nankana_distributers_mobile/features/home/home_shell.dart';
import 'package:nankana_distributers_mobile/features/home/models/home_models.dart';
import 'package:nankana_distributers_mobile/features/search/search_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Checkout from Home selects the existing Cart tab', (
    tester,
  ) async {
    final cart = await _pumpApp(tester);

    await _addOneItem(tester);
    expect(cart.quantityFor('home-item'), 1);
    expect(find.text('Added to cart'), findsOneWidget);

    await tester.tap(find.text('Checkout'));
    await tester.pumpAndSettle();

    final nav = tester.widget<AppBottomNavBar>(find.byType(AppBottomNavBar));
    expect(nav.currentIndex, 2);
    expect(find.byType(CartPage), findsNothing);
    expect(find.text('Home product'), findsOneWidget);
  });

  testWidgets('Guest checkout asks to sign in or create an account', (
    tester,
  ) async {
    final cart = await _pumpApp(tester);

    await _addOneItem(tester);
    await tester.tap(find.text('Checkout'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Proceed to Checkout'));
    await tester.pumpAndSettle();

    expect(find.text('Sign in to order'), findsOneWidget);
    expect(find.text('Create account'), findsOneWidget);
    expect(cart.quantityFor('home-item'), 1);
  });

  testWidgets('Search can continue shopping or open Cart with a back button', (
    tester,
  ) async {
    final cart = await _pumpApp(tester);

    await tester.tap(find.byTooltip('Search'));
    await tester.pumpAndSettle();
    expect(find.byType(SearchScreen), findsOneWidget);

    await _addOneItem(tester);
    await tester.tap(find.text('Continue shopping'));
    await tester.pumpAndSettle();

    expect(find.byType(SearchScreen), findsOneWidget);
    expect(find.text('Added to cart'), findsNothing);
    expect(cart.quantityFor('search-item'), 1);

    await _addOneItem(tester, confirmation: 'Update cart');
    await tester.tap(find.text('Checkout'));
    await tester.pumpAndSettle();

    expect(find.byType(CartPage), findsOneWidget);
    expect(find.text('Search product'), findsOneWidget);
    expect(cart.quantityFor('search-item'), 2);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(SearchScreen), findsOneWidget);
  });
}

Future<void> _addOneItem(
  WidgetTester tester, {
  String confirmation = 'Add to cart',
}) async {
  final add = find.byIcon(Icons.add);
  await tester.ensureVisible(add);
  await tester.tap(add);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.tap(find.byKey(ProductQuantitySheet.itemIncrementKey));
  await tester.pump();
  await tester.tap(find.text(confirmation));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

Future<CartController> _pumpApp(WidgetTester tester) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(430, 900);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
  SharedPreferences.setMockInitialValues({});
  final cart = CartController();
  addTearDown(cart.dispose);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        homeFeedControllerProvider.overrideWith(_TestHomeFeed.new),
        catalogApiProvider.overrideWithValue(_TestCatalogApi()),
      ],
      child: CartScope(
        controller: cart,
        child: MaterialApp(
          theme: AppTheme.light,
          onGenerateRoute: onGenerateAppRoute,
          home: const HomeShell(isGuest: true),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return cart;
}

class _TestHomeFeed extends HomeFeedController {
  @override
  Future<List<HomeSection>> build() async => const [
    HomeSection(
      type: HomeSectionType.productCollection,
      title: 'Products',
      products: [
        HomeProduct(
          id: 'home-item',
          brand: '',
          name: 'Home product',
          unit: 'piece',
          priceLabel: 'Rs. 100',
          unitPrice: 100,
          imageAsset: '',
          stockQuantity: 5,
        ),
      ],
    ),
  ];
}

class _TestCatalogApi implements CatalogApi {
  static const _page = PaginationMeta(
    currentPage: 1,
    lastPage: 1,
    perPage: 20,
    total: 1,
  );

  @override
  Future<PaginatedData<CatalogCompany>> fetchCompanies({
    int page = 1,
    int perPage = 20,
  }) async => const PaginatedData(items: [], meta: _page);

  @override
  Future<PaginatedData<CatalogProduct>> fetchSuggestedProducts({
    int page = 1,
    int perPage = 20,
  }) async => const PaginatedData(
    items: [
      CatalogProduct(
        id: 'search-item',
        brandId: '1',
        companyId: '1',
        brandName: '',
        name: 'Search product',
        unit: 'piece',
        priceLabel: 'Rs. 100',
        unitPrice: 100,
        imageAsset: '',
        stockQuantity: 5,
      ),
    ],
    meta: _page,
  );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
