import '../../core/config/app_config.dart';
import '../../core/network/api_client.dart';
import '../../core/network/api_endpoints.dart';
import '../../core/network/api_exception.dart';
import '../../core/network/api_response.dart';
import 'models.dart';

/// Authenticated loyalty points API.
class LoyaltyApi {
  LoyaltyApi(this._client, this._config);

  final ApiClient _client;
  final AppConfig _config;

  /// Null when the server has no loyalty endpoints.
  Future<LoyaltySummary?> summary() async {
    try {
      final response = await _client.get<LoyaltySummary>(
        ApiEndpoints.loyalty,
        fromData: (raw) {
          if (raw is! Map) {
            throw FormatException(
              'Expected loyalty object, got ${raw.runtimeType}',
            );
          }
          return LoyaltySummary.fromJson(Map<String, dynamic>.from(raw));
        },
      );
      return response.data;
    } on NotFoundException {
      return null;
    }
  }

  Future<PaginatedData<LoyaltyEntry>> history({
    int page = 1,
    int perPage = 20,
  }) async {
    final response = await _client.get<List<LoyaltyEntry>>(
      ApiEndpoints.loyaltyHistory,
      queryParameters: {'page': page, 'per_page': perPage},
      fromData: (raw) =>
          _maps(raw).map(LoyaltyEntry.fromJson).toList(growable: false),
    );
    final meta = response.meta;
    if (meta == null) {
      throw const FormatException('Paginated response missing meta.');
    }
    return PaginatedData(items: response.data, meta: meta);
  }

  Future<List<LoyaltyReward>> rewards() async {
    final response = await _client.get<List<LoyaltyReward>>(
      ApiEndpoints.loyaltyRewards,
      fromData: (raw) => _maps(raw)
          .map(
            (json) => LoyaltyReward(
              id: (json['id'] as num).toInt(),
              name: json['name'] as String? ?? '',
              points: (json['points'] as num).toInt(),
              imageUrl: _config.storageUrl(json['image_url'] as String?),
            ),
          )
          .toList(growable: false),
    );
    return response.data;
  }

  Iterable<Map<String, dynamic>> _maps(Object? raw) {
    if (raw is! List) {
      throw FormatException('Expected loyalty list, got ${raw.runtimeType}');
    }
    return raw.whereType<Map>().map(Map<String, dynamic>.from);
  }
}
