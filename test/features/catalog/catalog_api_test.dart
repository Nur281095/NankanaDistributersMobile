import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';
import 'package:nankana_distributers_mobile/core/auth/token_storage.dart';
import 'package:nankana_distributers_mobile/core/config/app_config.dart';
import 'package:nankana_distributers_mobile/core/network/api_client.dart';
import 'package:nankana_distributers_mobile/core/network/api_endpoints.dart';
import 'package:nankana_distributers_mobile/core/network/auth_interceptor.dart';
import 'package:nankana_distributers_mobile/features/catalog/data/catalog_api.dart';
import 'package:nankana_distributers_mobile/features/catalog/models/catalog_models.dart';

void main() {
  late Dio dio;
  late DioAdapter adapter;
  late CatalogApi catalogApi;

  const config = AppConfig(
    apiBaseUrl: 'https://nankanadistributors.com/api/v1',
    appUrl: 'https://nankanadistributors.com',
  );

  setUp(() {
    dio = ApiClient.createDio(
      config: config,
      authInterceptor: AuthInterceptor(
        tokenStorage: MemoryTokenStorage(),
        onUnauthorized: () async {},
      ),
    );
    adapter = DioAdapter(dio: dio);
    catalogApi = CatalogApi(
      client: ApiClient(dio: dio, config: config),
      config: config,
    );
  });

  test('fetchCompanies maps paginated companies and storage URLs', () async {
    adapter.onGet(
      ApiEndpoints.companies,
      (server) => server.reply(200, {
        'success': true,
        'message': null,
        'data': [
          {
            'id': 1,
            'name': 'Nestlé Pakistan',
            'slug': 'nestle',
            'logo': 'catalog/companies/nestle.png',
            'description': 'Dairy and beverages',
            'status': 'active',
            'sort_order': 1,
          },
        ],
        'meta': {
          'current_page': 1,
          'last_page': 2,
          'per_page': 20,
          'total': 21,
          'from': 1,
          'to': 1,
        },
        'links': {'first': null, 'last': null, 'prev': null, 'next': null},
      }),
      queryParameters: {'page': 1, 'per_page': 20},
    );

    final page = await catalogApi.fetchCompanies();
    expect(page.items, hasLength(1));
    expect(page.hasMorePages, isTrue);
    expect(page.items.first.id, '1');
    expect(page.items.first.name, 'Nestlé Pakistan');
    expect(
      page.items.first.logoAsset,
      'https://nankanadistributors.com/storage/catalog/companies/nestle.png',
    );
  });

  test('fetchBrandProducts maps prices, stock, and brand name', () async {
    adapter.onGet(
      ApiEndpoints.brandProducts(2),
      (server) => server.reply(200, {
        'success': true,
        'message': null,
        'data': [
          {
            'id': 42,
            'company_id': 1,
            'brand_id': 2,
            'name': 'Nido Fortigrow',
            'slug': 'nido',
            'sku_code': 'NIDO-400G',
            'image': 'catalog/products/nido.jpg',
            'regular_price': '2720.00',
            'sale_price': '2450.00',
            'stock_quantity': 3,
            'in_stock': true,
            'unit': '900g',
            'items_per_carton': 12,
            'pack_label': 'Box',
            'status': 'active',
            'is_featured': true,
            'is_suggested': false,
            'brand': {'id': 2, 'name': 'Nestle', 'slug': 'nestle'},
          },
        ],
        'meta': {'current_page': 1, 'last_page': 1, 'per_page': 20, 'total': 1},
      }),
      queryParameters: {'page': 1, 'per_page': 20},
    );

    final page = await catalogApi.fetchBrandProducts('2');
    final product = page.items.single;
    expect(product.id, '42');
    expect(product.brandName, 'Nestle');
    expect(product.unitPrice, 2450);
    expect(product.discountLabel, '-10%');
    expect(product.stockState, CatalogStockState.lowStock);
    expect(product.stockQuantity, 3);
    expect(product.itemsPerCarton, 12);
    expect(product.packLabel, 'Box');
    expect(product.hasPackOption, isTrue);
    expect(
      product.imageAsset,
      'https://nankanadistributors.com/storage/catalog/products/nido.jpg',
    );
  });

  test('fetchProduct maps detail gallery and description', () async {
    adapter.onGet(
      ApiEndpoints.product(42),
      (server) => server.reply(200, {
        'success': true,
        'message': null,
        'data': {
          'id': 42,
          'company_id': 1,
          'brand_id': 2,
          'name': 'Nido Fortigrow',
          'slug': 'nido',
          'sku_code': 'NIDO-400G',
          'image': 'catalog/products/nido.jpg',
          'regular_price': 2720,
          'sale_price': null,
          'stock_quantity': 0,
          'in_stock': false,
          'unit': '900g',
          'items_per_carton': null,
          'pack_label': null,
          'status': 'active',
          'is_featured': false,
          'is_suggested': false,
          'description': 'Full cream milk powder.',
          'low_stock_threshold': 5,
          'brand': {'id': 2, 'name': 'Nestle'},
          'images': [
            {
              'id': 1,
              'image_url': 'catalog/products/nido-2.jpg',
              'sort_order': 1,
            },
          ],
        },
      }),
    );

    final product = await catalogApi.fetchProduct('42');
    expect(product.description, 'Full cream milk powder.');
    expect(product.stockState, CatalogStockState.outOfStock);
    expect(product.hasPackOption, isFalse);
    expect(product.galleryAssets, hasLength(2));
    expect(
      product.galleryAssets.first,
      'https://nankanadistributors.com/storage/catalog/products/nido.jpg',
    );
  });

  test('searchProducts sends q and maps results', () async {
    adapter.onGet(
      ApiEndpoints.productsSearch,
      (server) => server.reply(200, {
        'success': true,
        'message': null,
        'data': [
          {
            'id': 7,
            'company_id': 1,
            'brand_id': 2,
            'name': 'Pepsi 1.5L',
            'slug': 'pepsi',
            'sku_code': 'PEP-15',
            'image': null,
            'regular_price': 180,
            'sale_price': null,
            'stock_quantity': 40,
            'in_stock': true,
            'unit': 'bottle',
            'items_per_carton': 6,
            'pack_label': null,
            'status': 'active',
            'is_featured': false,
            'is_suggested': true,
            'brand': {'id': 2, 'name': 'Pepsi'},
          },
        ],
        'meta': {'current_page': 1, 'last_page': 1, 'per_page': 20, 'total': 1},
      }),
      queryParameters: {'page': 1, 'per_page': 20, 'q': 'pepsi'},
    );

    final page = await catalogApi.searchProducts('pepsi');
    expect(page.items.single.name, 'Pepsi 1.5L');
    expect(page.items.single.stockState, CatalogStockState.inStock);
    expect(page.items.single.itemsPerCarton, 6);
    expect(page.items.single.packLabel, 'Carton');
  });

  test('fetchBrand maps nested company name', () async {
    adapter.onGet(
      ApiEndpoints.brand(2),
      (server) => server.reply(200, {
        'success': true,
        'message': null,
        'data': {
          'id': 2,
          'company_id': 1,
          'name': 'Nestle Dairy',
          'slug': 'nestle-dairy',
          'logo': 'catalog/brands/nestle.png',
          'description': 'Dairy line',
          'status': 'active',
          'sort_order': 1,
          'products_count': 12,
          'company': {'id': 1, 'name': 'Nestlé Pakistan', 'slug': 'nestle'},
        },
      }),
    );

    final brand = await catalogApi.fetchBrand('2');
    expect(brand.companyId, '1');
    expect(brand.companyName, 'Nestlé Pakistan');
    expect(brand.category, 'Dairy line');
  });
}
