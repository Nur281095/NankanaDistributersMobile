/// Standard Laravel API envelope used by every `/api/v1` endpoint.
///
/// ```json
/// { "success": true, "message": null, "data": {}, "meta": {...}, "links": {...} }
/// ```
class ApiResponse<T> {
  const ApiResponse({
    required this.success,
    required this.data,
    this.message,
    this.meta,
    this.links,
  });

  final bool success;
  final T data;
  final String? message;
  final PaginationMeta? meta;
  final PaginationLinks? links;

  bool get isPaginated => meta != null;

  /// Parses a full envelope and maps `data` with [fromData].
  factory ApiResponse.parse(
    Map<String, dynamic> json, {
    required T Function(Object? raw) fromData,
  }) {
    return ApiResponse<T>(
      success: json['success'] as bool? ?? false,
      message: json['message'] as String?,
      data: fromData(json['data']),
      meta: json['meta'] is Map<String, dynamic>
          ? PaginationMeta.fromJson(json['meta'] as Map<String, dynamic>)
          : null,
      links: json['links'] is Map<String, dynamic>
          ? PaginationLinks.fromJson(json['links'] as Map<String, dynamic>)
          : null,
    );
  }

  /// Convenience for endpoints that return a JSON object in `data`.
  factory ApiResponse.parseObject(
    Map<String, dynamic> json, {
    required T Function(Map<String, dynamic> data) fromJson,
  }) {
    return ApiResponse.parse(
      json,
      fromData: (raw) {
        if (raw is! Map<String, dynamic>) {
          throw FormatException(
            'Expected data object, got ${raw.runtimeType}',
          );
        }
        return fromJson(raw);
      },
    );
  }

  /// Convenience for endpoints that return a JSON array in `data`.
  factory ApiResponse.parseList(
    Map<String, dynamic> json, {
    required T Function(List<dynamic> data) fromList,
  }) {
    return ApiResponse.parse(
      json,
      fromData: (raw) {
        if (raw is! List) {
          throw FormatException(
            'Expected data list, got ${raw.runtimeType}',
          );
        }
        return fromList(raw);
      },
    );
  }
}

class PaginationMeta {
  const PaginationMeta({
    required this.currentPage,
    required this.lastPage,
    required this.perPage,
    required this.total,
    this.from,
    this.to,
  });

  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;
  final int? from;
  final int? to;

  bool get hasMorePages => currentPage < lastPage;

  factory PaginationMeta.fromJson(Map<String, dynamic> json) {
    return PaginationMeta(
      currentPage: _asInt(json['current_page']),
      lastPage: _asInt(json['last_page']),
      perPage: _asInt(json['per_page']),
      total: _asInt(json['total']),
      from: _asNullableInt(json['from']),
      to: _asNullableInt(json['to']),
    );
  }
}

class PaginationLinks {
  const PaginationLinks({
    this.first,
    this.last,
    this.prev,
    this.next,
  });

  final String? first;
  final String? last;
  final String? prev;
  final String? next;

  factory PaginationLinks.fromJson(Map<String, dynamic> json) {
    return PaginationLinks(
      first: json['first'] as String?,
      last: json['last'] as String?,
      prev: json['prev'] as String?,
      next: json['next'] as String?,
    );
  }
}

/// Typed paginated list result for feature APIs.
class PaginatedData<T> {
  const PaginatedData({
    required this.items,
    required this.meta,
    this.links,
    this.message,
  });

  final List<T> items;
  final PaginationMeta meta;
  final PaginationLinks? links;
  final String? message;

  bool get hasMorePages => meta.hasMorePages;
}

int _asInt(Object? value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.parse(value);
  throw FormatException('Expected int, got ${value.runtimeType}');
}

int? _asNullableInt(Object? value) {
  if (value == null) return null;
  return _asInt(value);
}
