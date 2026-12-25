/// Notifications domain models.
library;

enum NotificationType { order, offer, lowStock, payment, system, admin }

enum NotificationsViewState { loading, populated, empty, guest }

class AppNotification {
  const AppNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.timeLabel,
    this.unread = false,
    this.orderId,
    this.referenceType,
    this.referenceId,
    this.data,
  });

  final String id;
  final NotificationType type;
  final String title;
  final String body;
  final String timeLabel;
  final bool unread;

  /// Numeric order id as string when this notification deep-links to an order.
  final String? orderId;

  final String? referenceType;
  final int? referenceId;
  final Map<String, dynamic>? data;

  int? get numericId => int.tryParse(id);

  bool get opensOrder => orderId != null && orderId!.isNotEmpty;

  int? get offerId =>
      type == NotificationType.offer &&
          referenceType == 'offer' &&
          (referenceId ?? 0) > 0
      ? referenceId
      : null;

  AppNotification copyWith({bool? unread}) {
    return AppNotification(
      id: id,
      type: type,
      title: title,
      body: body,
      timeLabel: timeLabel,
      unread: unread ?? this.unread,
      orderId: orderId,
      referenceType: referenceType,
      referenceId: referenceId,
      data: data,
    );
  }
}
