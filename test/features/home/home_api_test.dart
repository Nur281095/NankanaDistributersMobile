import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';
import 'package:nankana_distributers_mobile/core/auth/token_storage.dart';
import 'package:nankana_distributers_mobile/core/config/app_config.dart';
import 'package:nankana_distributers_mobile/core/network/api_client.dart';
import 'package:nankana_distributers_mobile/core/network/api_endpoints.dart';
import 'package:nankana_distributers_mobile/core/network/auth_interceptor.dart';
import 'package:nankana_distributers_mobile/features/home/data/home_api.dart';
import 'package:nankana_distributers_mobile/features/home/models/home_models.dart';

void main() {
  late Dio dio;
  late DioAdapter adapter;
  late HomeApi homeApi;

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
    homeApi = HomeApi(
      client: ApiClient(dio: dio, config: config),
      config: config,
    );
  });

  test('maps slider, banner, and product collection sections', () async {
    adapter.onGet(
      ApiEndpoints.home,
      (server) => server.reply(200, {
        'success': true,
        'message': null,
        'data': {
          'sections': [
            {
              'id': 1,
              'type': 'slider',
              'title': 'Hero slider',
              'subtitle': null,
              'sort_order': 1,
              'data': {
                'autoplay': true,
                'interval_ms': 3500,
                'slides': [
                  {
                    'id': 10,
                    'image': 'marketing/home/hero.jpg',
                    'title': 'Stock up',
                    'subtitle': 'This week',
                    'link': {'type': 'product', 'value': '42', 'label': 'Nido'},
                    'sort_order': 1,
                  },
                ],
              },
            },
            {
              'id': 2,
              'type': 'product_collection',
              'title': 'On sale',
              'subtitle': null,
              'sort_order': 2,
              'data': {
                'source': 'on_sale',
                'limit': 10,
                'products': [
                  {
                    'id': 42,
                    'company_id': 1,
                    'brand_id': 2,
                    'name': 'Nido Fortigrow',
                    'slug': 'nido',
                    'sku_code': 'NIDO-400G',
                    'image': 'catalog/products/nido.jpg',
                    'regular_price': 2720,
                    'sale_price': 2450,
                    'stock_quantity': 12,
                    'in_stock': true,
                    'unit': '900g',
                    'items_per_carton': 12,
                    'pack_label': 'Carton',
                    'is_featured': true,
                    'is_suggested': false,
                    'brand': {'id': 2, 'name': 'Nestle', 'slug': 'nestle'},
                  },
                ],
              },
            },
            {
              'id': 3,
              'type': 'banner',
              'title': 'Promo banner',
              'subtitle': null,
              'sort_order': 3,
              'data': {
                'id': 7,
                'image': 'marketing/home/banners/placeholder-promo.jpg',
                'title': 'Save big',
                'link': {'type': 'company', 'value': '1', 'label': 'Nestle'},
              },
            },
          ],
        },
      }),
    );

    final sections = await homeApi.fetchSections();

    expect(sections, hasLength(3));
    expect(sections[0].type, HomeSectionType.slider);
    expect(sections[0].intervalMs, 3500);
    expect(
      sections[0].slides.first.imageAsset,
      'https://nankanadistributors.com/storage/marketing/home/hero.jpg',
    );
    expect(sections[0].slides.first.link?.type, HomeLinkType.product);

    expect(sections[1].type, HomeSectionType.productCollection);
    expect(sections[1].products, hasLength(1));
    final product = sections[1].products.first;
    expect(product.id, '42');
    expect(product.brand, 'Nestle');
    expect(product.unitPrice, 2450);
    expect(product.priceLabel, 'Rs 2,450');
    expect(product.originalPriceLabel, 'Rs 2,720');
    expect(product.discountLabel, '-10%');
    expect(product.stockQuantity, 12);
    expect(product.itemsPerCarton, 12);
    expect(product.packLabel, 'Carton');
    expect(
      product.imageAsset,
      'https://nankanadistributors.com/storage/catalog/products/nido.jpg',
    );

    expect(sections[2].type, HomeSectionType.banner);
    expect(sections[2].bannerAsset, 'assets/images/home/promo_banner.jpg');
    expect(sections[2].bannerLink?.type, HomeLinkType.company);
  });

  test('drops empty slider and unknown section types', () async {
    adapter.onGet(
      ApiEndpoints.home,
      (server) => server.reply(200, {
        'success': true,
        'data': {
          'sections': [
            {
              'id': 1,
              'type': 'slider',
              'title': 'Empty',
              'sort_order': 1,
              'data': {'autoplay': true, 'interval_ms': 4000, 'slides': []},
            },
            {
              'id': 2,
              'type': 'mystery',
              'title': 'Nope',
              'sort_order': 2,
              'data': {},
            },
            {
              'id': 3,
              'type': 'product_collection',
              'title': 'Featured',
              'sort_order': 3,
              'data': {'source': 'featured', 'limit': 5, 'products': []},
            },
          ],
        },
      }),
    );

    final sections = await homeApi.fetchSections();
    expect(sections, hasLength(1));
    expect(sections.first.title, 'Featured');
    expect(sections.first.products, isEmpty);
  });
}
