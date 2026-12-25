import '../../../core/config/app_config.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../../../core/network/api_response.dart';
import '../models/order_models.dart';

/// Authenticated orders API — list / show / cancel.
class OrdersApi {
  OrdersApi(this._client);

  final ApiClient _client;

  AppConfig get _config => _client.config;

  Future<PaginatedData<OrderSummary>> listOrders({
    required OrderListTab tab,
    int page = 1,
    int perPage = 20,
  }) async {
    final response = await _client.get<List<OrderSummary>>(
      ApiEndpoints.orders,
      queryParameters: {
        'status_group': tab.apiValue,
        'page': page,
        'per_page': perPage,
      },
      fromData: (raw) {
        if (raw is! List) {
          throw FormatException('Expected orders list, got ${raw.runtimeType}');
        }
        return raw
            .whereType<Map>()
            .map(
              (item) =>
                  mapOrderSummary(Map<String, dynamic>.from(item), tab: tab),
            )
            .toList();
      },
    );

    final meta = response.meta;
    if (meta == null) {
      throw const FormatException('Paginated response missing meta.');
    }

    return PaginatedData<OrderSummary>(
      items: response.data,
      meta: meta,
      links: response.links,
      message: response.message,
    );
  }

  Future<OrderDetail> getOrder(int orderId) async {
    final response = await _client.get<OrderDetail>(
      ApiEndpoints.order(orderId),
      fromData: (raw) {
        if (raw is! Map) {
          throw FormatException(
            'Expected order object, got ${raw.runtimeType}',
          );
        }
        return mapOrderDetail(Map<String, dynamic>.from(raw), config: _config);
      },
    );
    return _resolveMissingItemImages(response.data);
  }

  Future<OrderDetail> cancelOrder(int orderId) async {
    final response = await _client.post<OrderDetail>(
      ApiEndpoints.orderCancel(orderId),
      fromData: (raw) {
        if (raw is! Map) {
          throw FormatException(
            'Expected order object, got ${raw.runtimeType}',
          );
        }
        return mapOrderDetail(Map<String, dynamic>.from(raw), config: _config);
      },
    );
    return _resolveMissingItemImages(response.data);
  }

  /// Production may omit `items[].image` until API deploy; fall back to
  /// `GET /products/{id}` (same source product detail already uses).
  Future<OrderDetail> _resolveMissingItemImages(OrderDetail detail) async {
    final missingIndexes = <int>[];
    for (var i = 0; i < detail.items.length; i++) {
      final item = detail.items[i];
      final hasImage =
          item.imageAsset != null && item.imageAsset!.trim().isNotEmpty;
      final productId = int.tryParse(item.productId ?? '');
      if (!hasImage && productId != null && productId > 0) {
        missingIndexes.add(i);
      }
    }
    if (missingIndexes.isEmpty) return detail;

    final imagesByIndex = <int, String>{};
    await Future.wait(
      missingIndexes.map((index) async {
        final productId = int.parse(detail.items[index].productId!);
        try {
          final response = await _client.get<String?>(
            ApiEndpoints.product(productId),
            fromData: (raw) {
              if (raw is! Map) return null;
              final path = Map<String, dynamic>.from(raw)['image'] as String?;
              final url = _config.storageUrl(path);
              return url.isEmpty ? null : url;
            },
          );
          final url = response.data;
          if (url != null) imagesByIndex[index] = url;
        } catch (_) {
          // Keep placeholder if product lookup fails.
        }
      }),
    );

    if (imagesByIndex.isEmpty) return detail;

    return detail.copyWith(
      items: [
        for (var i = 0; i < detail.items.length; i++)
          imagesByIndex.containsKey(i)
              ? detail.items[i].copyWith(imageAsset: imagesByIndex[i])
              : detail.items[i],
      ],
    );
  }

  Future<OrderPaymentSnapshot> getPaymentSnapshot(int orderId) async {
    final response = await _client.get<OrderPaymentSnapshot>(
      ApiEndpoints.order(orderId),
      fromData: (raw) {
        if (raw is! Map) {
          throw FormatException(
            'Expected order object, got ${raw.runtimeType}',
          );
        }
        return OrderPaymentSnapshot.fromJson(Map<String, dynamic>.from(raw));
      },
    );
    return response.data;
  }
}

/// Payment-relevant fields from `GET /orders/{id}`.
class OrderPaymentSnapshot {
  const OrderPaymentSnapshot({
    required this.id,
    required this.orderNumber,
    required this.paymentStatus,
    required this.paymentMethod,
    required this.grandTotal,
  });

  final int id;
  final String orderNumber;
  final String paymentStatus;
  final String paymentMethod;
  final double grandTotal;

  bool get isPaid => paymentStatus == 'paid';
  bool get isFailed => paymentStatus == 'failed';
  bool get isPending =>
      paymentStatus == 'pending' || paymentStatus == 'cod_pending';

  factory OrderPaymentSnapshot.fromJson(Map<String, dynamic> json) {
    return OrderPaymentSnapshot(
      id: (json['id'] as num?)?.toInt() ?? 0,
      orderNumber: json['order_number'] as String? ?? '',
      paymentStatus: json['payment_status'] as String? ?? 'pending',
      paymentMethod: json['payment_method'] as String? ?? '',
      grandTotal: _asDouble(json['grand_total']),
    );
  }
}

OrderSummary mapOrderSummary(
  Map<String, dynamic> json, {
  required OrderListTab tab,
}) {
  final id = _asInt(json['id']);
  final number = json['order_number'] as String? ?? '';
  return OrderSummary(
    id: '$id',
    orderNumber: _displayOrderNumber(number),
    dateLabel: formatOrderDate(_parseDate(json['created_at'])),
    fulfillment: parseFulfillmentStatus(json['order_status'] as String?),
    payment: parsePaymentChipStatus(json['payment_status'] as String?),
    itemCount: _asInt(json['items_count']),
    grandTotal: _asDouble(json['grand_total']),
    tab: tab,
  );
}

OrderDetail mapOrderDetail(
  Map<String, dynamic> json, {
  AppConfig config = AppConfig.production,
}) {
  final id = _asInt(json['id']);
  final number = json['order_number'] as String? ?? '';
  final method = json['payment_method'] as String? ?? 'cod';
  final isOnline = method == 'jazzcash' || method == 'easypaisa';
  final deadline = _parseDate(json['cancellation_deadline']);
  final canCancel = json['can_cancel'] == true;

  final itemsRaw = json['items'];
  final items = <OrderLineItem>[];
  if (itemsRaw is List) {
    for (final raw in itemsRaw.whereType<Map>()) {
      final item = Map<String, dynamic>.from(raw);
      final qty = _asInt(item['quantity']);
      final unit = _asDouble(item['unit_price']);
      final product = item['product'];
      final productMap = product is Map
          ? Map<String, dynamic>.from(product)
          : null;
      final productIdRaw = item['product_id'] ?? productMap?['id'];
      final productId = switch (productIdRaw) {
        final int n => '$n',
        final num n => '${n.toInt()}',
        final String s when s.trim().isNotEmpty => s.trim(),
        _ => null,
      };
      final imagePath =
          item['image'] as String? ?? productMap?['image'] as String?;
      final imageUrl = config.storageUrl(imagePath);
      items.add(
        OrderLineItem(
          name: item['product_name'] as String? ?? 'Item',
          productId: productId,
          sku: item['sku_code'] as String?,
          qty: qty,
          unitPrice: unit,
          compareAtPrice: item['original_unit_price'] == null
              ? null
              : _asDouble(item['original_unit_price']),
          imageAsset: imageUrl.isEmpty ? null : imageUrl,
          isOutOfStock: item['is_out_of_stock'] == true,
        ),
      );
    }
  }

  final logsRaw = json['status_logs'];
  final timeline = <OrderTimelineEvent>[];
  if (logsRaw is List) {
    // Newest first for the detail timeline UI.
    final logs = logsRaw.whereType<Map>().toList().reversed.toList();
    for (var i = 0; i < logs.length; i++) {
      final log = Map<String, dynamic>.from(logs[i]);
      final status = log['new_status'] as String?;
      final note = (log['note'] as String?)?.trim();
      final title = (note != null && note.isNotEmpty)
          ? note
          : parseFulfillmentStatus(status).label;
      timeline.add(
        OrderTimelineEvent(
          title: title,
          timeLabel: formatOrderDateTime(_parseDate(log['created_at'])),
          isLatest: i == 0,
        ),
      );
    }
  }

  final city = (json['city'] as String?)?.trim() ?? '';
  final area = (json['area'] as String?)?.trim() ?? '';
  final address = (json['delivery_address'] as String?)?.trim() ?? '';
  final addressParts = <String>[
    if (address.isNotEmpty) address,
    if (area.isNotEmpty) area,
    if (city.isNotEmpty) city,
  ];

  final phone = (json['customer_phone'] as String?)?.trim() ?? '';
  final name = (json['customer_name'] as String?)?.trim() ?? '';

  return OrderDetail(
    id: '$id',
    orderNumber: _displayOrderNumber(number),
    placedAtLabel: formatOrderDateTime(_parseDate(json['created_at'])),
    fulfillment: parseFulfillmentStatus(json['order_status'] as String?),
    payment: parsePaymentChipStatus(json['payment_status'] as String?),
    paymentMethodLabel: _paymentMethodLabel(method),
    paymentMethodApi: method,
    isOnlinePayment: isOnline,
    isJazzCash: method == 'jazzcash',
    items: items,
    deliveryName: name.isNotEmpty ? name : 'Delivery',
    deliveryAddress: [...addressParts, if (phone.isNotEmpty) phone].join(', '),
    subtotal: _asDouble(json['subtotal']),
    deliveryFee: _asDouble(json['delivery_charges']),
    discountAmount: _asDouble(json['discount_amount']),
    pointsEarned: _asDouble(json['points_earned']).toInt(),
    pointsRedeemed: _asDouble(json['points_redeemed']).toInt(),
    giftName: json['gift_name'] as String?,
    tax: _asDouble(json['tax_amount']),
    taxPercent: _asDouble(json['tax_percent']),
    grandTotal: _asDouble(json['grand_total']),
    refundDue: _asDouble(json['refund_due']),
    timeline: timeline,
    canCancel: canCancel,
    cancellationDeadline: deadline,
    cancelCountdownLabel: formatCancelCountdown(deadline),
  );
}

FulfillmentStatus parseFulfillmentStatus(String? value) {
  return switch (value) {
    'packed' => FulfillmentStatus.packed,
    'on_way' => FulfillmentStatus.onWay,
    'delivered' => FulfillmentStatus.delivered,
    'cancelled' => FulfillmentStatus.cancelled,
    'out_of_stock' => FulfillmentStatus.outOfStock,
    _ => FulfillmentStatus.received,
  };
}

PaymentChipStatus parsePaymentChipStatus(String? value) {
  return switch (value) {
    'paid' => PaymentChipStatus.paid,
    'failed' => PaymentChipStatus.failed,
    'cod_pending' => PaymentChipStatus.codPending,
    'refunded' => PaymentChipStatus.refunded,
    _ => PaymentChipStatus.pending,
  };
}

String formatOrderDate(DateTime? dt) {
  if (dt == null) return '';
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

String formatOrderDateTime(DateTime? dt) {
  if (dt == null) return '';
  final hour12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
  final minute = dt.minute.toString().padLeft(2, '0');
  final period = dt.hour < 12 ? 'AM' : 'PM';
  return '${formatOrderDate(dt)} • $hour12:$minute $period';
}

String formatCancelCountdown(DateTime? deadline, {DateTime? now}) {
  if (deadline == null) return '';
  final remaining = deadline.difference(now ?? DateTime.now());
  if (remaining.isNegative || remaining.inSeconds <= 0) return '';
  final minutes = remaining.inMinutes;
  final seconds = remaining.inSeconds % 60;
  return '${minutes.toString().padLeft(2, '0')}:'
      '${seconds.toString().padLeft(2, '0')}';
}

String _displayOrderNumber(String number) {
  if (number.isEmpty) return '#—';
  return number.startsWith('#') ? number : '#$number';
}

String _paymentMethodLabel(String method) {
  return switch (method) {
    'jazzcash' => 'JazzCash',
    'easypaisa' => 'Easypaisa',
    'cod' => 'COD',
    _ => method,
  };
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

double _asDouble(Object? value) {
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? 0;
  return 0;
}
