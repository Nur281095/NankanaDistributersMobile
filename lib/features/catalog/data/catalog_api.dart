import '../../../core/config/app_config.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../../../core/network/api_response.dart';
import '../../cart/models/cart_models.dart';
import '../models/catalog_models.dart';

/// Public catalog endpoints — companies → brands → products + search.
class CatalogApi {
  CatalogApi({required ApiClient client, required AppConfig config})
    : _client = client,
      _config = config;

  final ApiClient _client;
  final AppConfig _config;

  Future<PaginatedData<CatalogCompany>> fetchCompanies({
    int page = 1,
    int perPage = 20,
  }) {
    return _getPage(
      ApiEndpoints.companies,
      page: page,
      perPage: perPage,
      mapItem: _mapCompany,
    );
  }

  Future<CatalogCompany> fetchCompany(String companyId) async {
    final response = await _client.get<CatalogCompany>(
      ApiEndpoints.company(_requireId(companyId)),
      fromData: (raw) {
        if (raw is! Map) {
          throw FormatException(
            'Expected company object, got ${raw.runtimeType}',
          );
        }
        return _mapCompany(Map<String, dynamic>.from(raw));
      },
    );
    return response.data;
  }

  Future<PaginatedData<CatalogBrand>> fetchCompanyBrands(
    String companyId, {
    int page = 1,
    int perPage = 20,
  }) {
    return _getPage(
      ApiEndpoints.companyBrands(_requireId(companyId)),
      page: page,
      perPage: perPage,
      mapItem: _mapBrand,
    );
  }

  Future<CatalogBrand> fetchBrand(String brandId) async {
    final response = await _client.get<CatalogBrand>(
      ApiEndpoints.brand(_requireId(brandId)),
      fromData: (raw) {
        if (raw is! Map) {
          throw FormatException(
            'Expected brand object, got ${raw.runtimeType}',
          );
        }
        return _mapBrand(Map<String, dynamic>.from(raw));
      },
    );
    return response.data;
  }

  Future<PaginatedData<CatalogProduct>> fetchBrandProducts(
    String brandId, {
    int page = 1,
    int perPage = 20,
  }) {
    return _getPage(
      ApiEndpoints.brandProducts(_requireId(brandId)),
      page: page,
      perPage: perPage,
      mapItem: _mapProduct,
    );
  }

  Future<CatalogProduct> fetchProduct(String productId) async {
    final response = await _client.get<CatalogProduct>(
      ApiEndpoints.product(_requireId(productId)),
      fromData: (raw) {
        if (raw is! Map) {
          throw FormatException(
            'Expected product object, got ${raw.runtimeType}',
          );
        }
        return _mapProduct(Map<String, dynamic>.from(raw), detailed: true);
      },
    );
    return response.data;
  }

  Future<CatalogOffer> fetchOffer(int offerId) async {
    final response = await _client.get<CatalogOffer>(
      ApiEndpoints.offer(offerId),
      fromData: (raw) {
        if (raw is! Map) throw const FormatException('Expected offer details.');
        return CatalogOffer(
          title: raw['title'] as String? ?? '',
          description: raw['description'] as String? ?? '',
          imageUrl: _config.storageUrl(raw['image'] as String?),
          endDate: DateTime.tryParse(raw['end_date'] as String? ?? ''),
        );
      },
    );
    return response.data;
  }

  Future<PaginatedData<CatalogProduct>> fetchOfferProducts(
    int offerId, {
    int page = 1,
  }) => _getPage(
    ApiEndpoints.offerProducts(offerId),
    page: page,
    perPage: 20,
    mapItem: _mapProduct,
  );

  Future<PaginatedData<CatalogProduct>> searchProducts(
    String query, {
    int page = 1,
    int perPage = 20,
  }) {
    return _getPage(
      ApiEndpoints.productsSearch,
      page: page,
      perPage: perPage,
      extraQuery: {'q': query.trim()},
      mapItem: _mapProduct,
    );
  }

  Future<PaginatedData<CatalogProduct>> fetchSuggestedProducts({
    int page = 1,
    int perPage = 20,
  }) {
    return _getPage(
      ApiEndpoints.productsSuggested,
      page: page,
      perPage: perPage,
      mapItem: _mapProduct,
    );
  }

  Future<PaginatedData<T>> _getPage<T>(
    String path, {
    required int page,
    required int perPage,
    required T Function(Map<String, dynamic> json) mapItem,
    Map<String, dynamic>? extraQuery,
  }) async {
    final response = await _client.get<List<T>>(
      path,
      queryParameters: {'page': page, 'per_page': perPage, ...?extraQuery},
      fromData: (raw) {
        if (raw is! List) {
          throw FormatException('Expected list data, got ${raw.runtimeType}');
        }
        return raw
            .whereType<Map>()
            .map((item) => mapItem(Map<String, dynamic>.from(item)))
            .toList();
      },
    );

    final meta = response.meta;
    if (meta == null) {
      throw const FormatException('Paginated response missing meta.');
    }

    return PaginatedData<T>(
      items: response.data,
      meta: meta,
      links: response.links,
      message: response.message,
    );
  }

  CatalogCompany _mapCompany(Map<String, dynamic> json) {
    final name = json['name'] as String? ?? '';
    final brandsCount = _asIntOrNull(json['brands_count']);
    final description = (json['description'] as String?)?.trim();

    return CatalogCompany(
      id: '${_asIntOrNull(json['id']) ?? json['id']}',
      name: name,
      subtitle: description?.isNotEmpty == true
          ? description!
          : 'Certified wholesale partner',
      logoAsset: _config.storageUrl(json['logo'] as String?),
      fullName: name,
      categoryLabel: 'Official Partner',
      description: description,
      productCount: brandsCount ?? 0,
      isOfficialPartner: true,
    );
  }

  CatalogBrand _mapBrand(Map<String, dynamic> json) {
    final company = json['company'];
    final companyMap = company is Map
        ? Map<String, dynamic>.from(company)
        : null;
    final companyId =
        _asIntOrNull(json['company_id']) ??
        (companyMap != null ? _asIntOrNull(companyMap['id']) : null);
    final companyName = companyMap?['name'] as String?;
    final description = (json['description'] as String?)?.trim();

    return CatalogBrand(
      id: '${_asIntOrNull(json['id']) ?? json['id']}',
      companyId: '${companyId ?? ''}',
      name: json['name'] as String? ?? '',
      category: description?.isNotEmpty == true ? description! : 'Brand',
      logoAsset: _config.storageUrl(json['logo'] as String?),
      companyName: companyName,
    );
  }

  CatalogProduct _mapProduct(
    Map<String, dynamic> json, {
    bool detailed = false,
  }) {
    final regular = _asDouble(json['regular_price']);
    final sale = json['sale_price'] == null
        ? null
        : _asDouble(json['sale_price']);
    final effective = sale ?? regular;
    final stockQty = _asIntOrNull(json['stock_quantity']) ?? 0;
    final rawItemsPerCarton = _asIntOrNull(json['items_per_carton']);
    final itemsPerCarton = rawItemsPerCarton != null && rawItemsPerCarton >= 2
        ? rawItemsPerCarton
        : null;
    final rawPackLabel = (json['pack_label'] as String?)?.trim();
    final inStock = json['in_stock'] as bool? ?? stockQty > 0;
    final lowThreshold = _asIntOrNull(json['low_stock_threshold']);

    final brand = json['brand'];
    final brandName = brand is Map ? (brand['name'] as String? ?? '') : '';

    final primaryImage = _config.storageUrl(json['image'] as String?);
    final gallery = <String>[];
    final imagesRaw = json['images'];
    if (imagesRaw is List) {
      for (final item in imagesRaw.whereType<Map>()) {
        final url = _config.storageUrl(
          Map<String, dynamic>.from(item)['image_url'] as String?,
        );
        if (url.isNotEmpty) gallery.add(url);
      }
    }
    if (primaryImage.isNotEmpty && !gallery.contains(primaryImage)) {
      gallery.insert(0, primaryImage);
    }

    return CatalogProduct(
      id: '${_asIntOrNull(json['id']) ?? json['id']}',
      brandId: '${_asIntOrNull(json['brand_id']) ?? ''}',
      companyId: '${_asIntOrNull(json['company_id']) ?? ''}',
      brandName: brandName,
      name: json['name'] as String? ?? '',
      unit: json['unit'] as String? ?? '',
      priceLabel: formatRs(effective),
      unitPrice: effective,
      imageAsset: primaryImage.isNotEmpty
          ? primaryImage
          : (gallery.isNotEmpty ? gallery.first : ''),
      originalPriceLabel: sale != null && sale < regular
          ? formatRs(regular)
          : null,
      discountLabel: _discountLabel(regular, sale),
      stockState: _stockState(
        inStock: inStock,
        quantity: stockQty,
        lowStockThreshold: lowThreshold,
      ),
      stockQuantity: stockQty,
      itemsPerCarton: itemsPerCarton,
      packLabel: itemsPerCarton == null || rawPackLabel?.isNotEmpty != true
          ? (itemsPerCarton == null ? null : 'Carton')
          : rawPackLabel,
      sku: json['sku_code'] as String?,
      unitDetail: json['unit'] as String?,
      description: (json['description'] as String?)?.trim(),
      galleryAssets: gallery,
    );
  }

  static CatalogStockState _stockState({
    required bool inStock,
    required int quantity,
    int? lowStockThreshold,
  }) {
    if (!inStock || quantity <= 0) return CatalogStockState.outOfStock;
    final threshold = lowStockThreshold ?? 5;
    if (quantity <= threshold) return CatalogStockState.lowStock;
    return CatalogStockState.inStock;
  }

  static String? _discountLabel(double regular, double? sale) {
    if (sale == null || sale >= regular || regular <= 0) return null;
    final pct = (((regular - sale) / regular) * 100).round();
    if (pct <= 0) return null;
    return '-$pct%';
  }

  static int _requireId(String raw) {
    final id = int.tryParse(raw.trim());
    if (id == null) {
      throw FormatException('Invalid catalog id: $raw');
    }
    return id;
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
