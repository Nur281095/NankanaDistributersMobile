import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../../../core/network/api_response.dart';
import '../models/notification_models.dart';

/// Authenticated notifications inbox API.
class NotificationsApi {
  NotificationsApi(this._client);

  final ApiClient _client;

  Future<bool> offerNotificationsEnabled() async {
    final response = await _client.get<bool>(
      ApiEndpoints.notificationPreferences,
      fromData: _readOfferPreference,
    );
    return response.data;
  }

  Future<bool> setOfferNotificationsEnabled(bool enabled) async {
    final response = await _client.patch<bool>(
      ApiEndpoints.notificationPreferences,
      data: {'offer_notifications': enabled},
      fromData: _readOfferPreference,
    );
    return response.data;
  }

  bool _readOfferPreference(Object? raw) {
    if (raw is! Map || raw['offer_notifications'] is! bool) {
      throw const FormatException('Expected notification preference.');
    }
    return raw['offer_notifications'] as bool;
  }

  Future<PaginatedData<AppNotification>> list({
    int page = 1,
    int perPage = 20,
    bool? isRead,
  }) async {
    final response = await _client.get<List<AppNotification>>(
      ApiEndpoints.notifications,
      queryParameters: {'page': page, 'per_page': perPage, 'is_read': ?isRead},
      fromData: (raw) {
        if (raw is! List) {
          throw FormatException(
            'Expected notifications list, got ${raw.runtimeType}',
          );
        }
        return raw
            .whereType<Map>()
            .map((item) => mapNotification(Map<String, dynamic>.from(item)))
            .toList();
      },
    );

    final meta = response.meta;
    if (meta == null) {
      throw const FormatException('Paginated response missing meta.');
    }

    return PaginatedData<AppNotification>(
      items: response.data,
      meta: meta,
      links: response.links,
      message: response.message,
    );
  }

  Future<int> unreadCount() async {
    final response = await _client.get<int>(
      ApiEndpoints.notificationsUnreadCount,
      fromData: (raw) {
        if (raw is! Map) {
          throw FormatException(
            'Expected unread count object, got ${raw.runtimeType}',
          );
        }
        final map = Map<String, dynamic>.from(raw);
        return _asInt(map['unread_count']);
      },
    );
    return response.data;
  }

  Future<AppNotification> markRead(int id) async {
    final response = await _client.patch<AppNotification>(
      ApiEndpoints.notificationRead(id),
      fromData: (raw) {
        if (raw is! Map) {
          throw FormatException(
            'Expected notification object, got ${raw.runtimeType}',
          );
        }
        return mapNotification(Map<String, dynamic>.from(raw));
      },
    );
    return response.data;
  }

  Future<int> markAllRead() async {
    final response = await _client.post<int>(
      ApiEndpoints.notificationsReadAll,
      fromData: (raw) {
        if (raw is! Map) {
          throw FormatException(
            'Expected mark-all-read object, got ${raw.runtimeType}',
          );
        }
        final map = Map<String, dynamic>.from(raw);
        return _asInt(map['updated_count']);
      },
    );
    return response.data;
  }
}

AppNotification mapNotification(Map<String, dynamic> json) {
  final id = _asInt(json['id']);
  final referenceType = json['reference_type'] as String?;
  final referenceId = _asIntOrNull(json['reference_id']);
  final data = _asStringKeyedMap(json['data']);
  final orderId = _resolveOrderId(
    referenceType: referenceType,
    referenceId: referenceId,
    data: data,
  );

  return AppNotification(
    id: '$id',
    type: parseNotificationType(json['type'] as String?),
    title: json['title'] as String? ?? '',
    body: json['message'] as String? ?? '',
    timeLabel: formatRelativeTime(_parseDate(json['created_at'])),
    unread: json['is_read'] != true,
    orderId: orderId,
    referenceType: referenceType,
    referenceId: referenceId,
    data: data,
  );
}

NotificationType parseNotificationType(String? value) {
  return switch (value) {
    'offer' => NotificationType.offer,
    'low_stock' => NotificationType.lowStock,
    'payment' => NotificationType.payment,
    'system' => NotificationType.system,
    'admin' => NotificationType.admin,
    _ => NotificationType.order,
  };
}

String? _resolveOrderId({
  required String? referenceType,
  required int? referenceId,
  required Map<String, dynamic>? data,
}) {
  if (referenceType == 'order' && referenceId != null && referenceId > 0) {
    return '$referenceId';
  }
  final fromData = data?['order_id'];
  if (fromData is num && fromData.toInt() > 0) {
    return '${fromData.toInt()}';
  }
  if (fromData is String) {
    final parsed = int.tryParse(fromData);
    if (parsed != null && parsed > 0) return '$parsed';
  }
  return null;
}

String formatRelativeTime(DateTime? dt, {DateTime? now}) {
  if (dt == null) return '';
  final current = now ?? DateTime.now();
  final diff = current.difference(dt);
  if (diff.isNegative || diff.inSeconds < 60) return 'Just now';
  if (diff.inMinutes < 60) {
    final m = diff.inMinutes;
    return '$m min ago';
  }
  if (diff.inHours < 24) {
    final h = diff.inHours;
    return h == 1 ? '1 hour ago' : '$h hours ago';
  }
  if (diff.inDays == 1) return 'Yesterday';
  if (diff.inDays < 7) return '${diff.inDays} days ago';
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
}

Map<String, dynamic>? _asStringKeyedMap(Object? value) {
  if (value is! Map) return null;
  return Map<String, dynamic>.from(value);
}

DateTime? _parseDate(Object? value) {
  if (value is! String || value.isEmpty) return null;
  return DateTime.tryParse(value)?.toLocal();
}

int _asInt(Object? value) {
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value) ?? 0;
  return 0;
}

int? _asIntOrNull(Object? value) {
  if (value == null) return null;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value);
  return null;
}
