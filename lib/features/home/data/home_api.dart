import '../../../core/config/app_config.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../../cart/models/cart_models.dart';
import '../models/home_models.dart';

/// `GET /api/v1/home` — CMS home feed.
class HomeApi {
  HomeApi({required ApiClient client, required AppConfig config})
    : _client = client,
      _config = config;

  final ApiClient _client;
  final AppConfig _config;

  static const _seededPromoPlaceholder =
      'marketing/home/banners/placeholder-promo.jpg';
  static const _bundledPromoBanner = 'assets/images/home/promo_banner.jpg';

  Future<void> saveSectionOrder({
    required int sectionId,
    required String revision,
    required List<int>? itemIds,
  }) async {
    await _client.patch<Object?>(
      ApiEndpoints.homeSectionOrder(sectionId),
      data: {'revision': revision, 'item_ids': itemIds},
      fromData: (_) => null,
    );
  }

  Future<List<HomeSection>> fetchSections() async {
    final response = await _client.get<List<HomeSection>>(
      ApiEndpoints.home,
      fromData: (raw) {
        if (raw is! Map) {
          throw FormatException(
            'Expected home data object, got ${raw.runtimeType}',
          );
        }
        final sections = raw['sections'];
        if (sections is! List) {
          throw FormatException(
            'Expected sections list, got ${sections.runtimeType}',
          );
        }
        return sections
            .whereType<Map>()
            .map((item) => _mapSection(Map<String, dynamic>.from(item)))
            .whereType<HomeSection>()
            .toList();
      },
    );
    return response.data;
  }

  HomeSection? _mapSection(Map<String, dynamic> json) {
    final type = json['type'] as String?;
    final data = json['data'];
    if (data is! Map) return null;
    final dataMap = Map<String, dynamic>.from(data);

    switch (type) {
      case 'slider':
        return _mapSlider(json, dataMap, HomeSectionType.slider);
      case 'promo_slider':
        return _mapSlider(json, dataMap, HomeSectionType.promoSlider);
      case 'banner':
        return _mapBanner(json, dataMap);
      case 'product_collection':
        return _mapProductCollection(json, dataMap);
      default:
        return null;
    }
  }

  HomeSection? _mapSlider(
    Map<String, dynamic> json,
    Map<String, dynamic> data,
    HomeSectionType type,
  ) {
    final slidesRaw = data['slides'];
    if (slidesRaw is! List || slidesRaw.isEmpty) return null;

    final slides = slidesRaw
        .whereType<Map>()
        .map((item) {
          final map = Map<String, dynamic>.from(item);
          final image = _config.storageUrl(map['image'] as String?);
          if (image.isEmpty) return null;
          return HomeSlide(
            id: _asIntOrNull(map['id']),
            imageAsset: image,
            title: map['title'] as String?,
            subtitle: map['subtitle'] as String?,
            link: _mapLink(map['link']),
          );
        })
        .whereType<HomeSlide>()
        .toList();

    if (slides.isEmpty) return null;

    return HomeSection(
      id: _asIntOrNull(json['id']),
      type: type,
      title: json['title'] as String?,
      subtitle: json['subtitle'] as String?,
      slides: slides,
      orderRevision: json['order_revision'] as String?,
      autoplay: data['autoplay'] as bool? ?? true,
      intervalMs: _asIntOrNull(data['interval_ms']) ?? 4000,
    );
  }

  HomeSection? _mapBanner(
    Map<String, dynamic> json,
    Map<String, dynamic> data,
  ) {
    final rawImage = (data['image'] as String?)?.trim();
    final image = rawImage != null && rawImage.endsWith(_seededPromoPlaceholder)
        ? _bundledPromoBanner
        : _config.storageUrl(rawImage);
    if (image.isEmpty) return null;

    return HomeSection(
      id: _asIntOrNull(json['id']),
      type: HomeSectionType.banner,
      title: json['title'] as String? ?? data['title'] as String?,
      subtitle: json['subtitle'] as String?,
      bannerAsset: image,
      bannerLink: _mapLink(data['link']),
    );
  }

  HomeSection? _mapProductCollection(
    Map<String, dynamic> json,
    Map<String, dynamic> data,
  ) {
    final productsRaw = data['products'];
    final products = productsRaw is List
        ? productsRaw
              .whereType<Map>()
              .map((item) => _mapProduct(Map<String, dynamic>.from(item)))
              .toList()
        : <HomeProduct>[];

    return HomeSection(
      id: _asIntOrNull(json['id']),
      type: HomeSectionType.productCollection,
      title: json['title'] as String?,
      subtitle: json['subtitle'] as String?,
      seeAllLabel: 'See all',
      products: products,
      orderRevision: json['order_revision'] as String?,
      hasOrderOverride: json['has_order_override'] == true,
    );
  }

  HomeProduct _mapProduct(Map<String, dynamic> json) {
    final regular = _asDouble(json['regular_price']);
    final sale = json['sale_price'] == null
        ? null
        : _asDouble(json['sale_price']);
    final effective = sale ?? regular;
    final brand = json['brand'];
    final brandName = brand is Map ? (brand['name'] as String? ?? '') : '';
    final stockQuantity = _asIntOrNull(json['stock_quantity']);
    final rawItemsPerCarton = _asIntOrNull(json['items_per_carton']);
    final itemsPerCarton = rawItemsPerCarton != null && rawItemsPerCarton >= 2
        ? rawItemsPerCarton
        : null;
    final rawPackLabel = (json['pack_label'] as String?)?.trim();

    return HomeProduct(
      id: '${_asIntOrNull(json['id']) ?? json['id']}',
      brand: brandName,
      name: json['name'] as String? ?? '',
      unit: json['unit'] as String? ?? '',
      priceLabel: formatRs(effective),
      unitPrice: effective,
      originalPriceLabel: sale != null && sale < regular
          ? formatRs(regular)
          : null,
      discountLabel: _discountLabel(regular, sale),
      imageAsset: _config.storageUrl(json['image'] as String?),
      sku: json['sku_code'] as String?,
      inStock: json['in_stock'] as bool? ?? true,
      stockQuantity: stockQuantity,
      itemsPerCarton: itemsPerCarton,
      packLabel: itemsPerCarton == null || rawPackLabel?.isNotEmpty != true
          ? (itemsPerCarton == null ? null : 'Carton')
          : rawPackLabel,
      brandId: _asIntOrNull(json['brand_id']),
      companyId: _asIntOrNull(json['company_id']),
    );
  }

  HomeLink? _mapLink(Object? raw) {
    if (raw is! Map) return null;
    final map = Map<String, dynamic>.from(raw);
    final typeRaw = map['type'] as String?;
    final value = map['value']?.toString();
    if (typeRaw == null || value == null || value.isEmpty) return null;

    final type = switch (typeRaw) {
      'product' => HomeLinkType.product,
      'brand' => HomeLinkType.brand,
      'company' => HomeLinkType.company,
      'offer' => HomeLinkType.offer,
      'url' => HomeLinkType.url,
      _ => null,
    };
    if (type == null) return null;

    return HomeLink(type: type, value: value, label: map['label'] as String?);
  }

  static String? _discountLabel(double regular, double? sale) {
    if (sale == null || sale >= regular || regular <= 0) return null;
    final pct = (((regular - sale) / regular) * 100).round();
    if (pct <= 0) return null;
    return '-$pct%';
  }

  static double _asDouble(Object? value) {
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0;
    return 0;
  }

  static int? _asIntOrNull(Object? value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }
}
