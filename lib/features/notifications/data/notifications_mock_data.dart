import '../models/notification_models.dart';

/// Phase 6 mock notifications inbox — mirrors the Figma populated state.
abstract final class NotificationsMockData {
  static const List<AppNotification> items = [
    AppNotification(
      id: 'n-1',
      type: NotificationType.order,
      title: 'Order #ND-982341 has been packed',
      body: 'Your order is packed and ready for dispatch. It will be on '
          'its way shortly.',
      timeLabel: '10 min ago',
      unread: true,
      orderId: 'ND-982341',
    ),
    AppNotification(
      id: 'n-2',
      type: NotificationType.offer,
      title: 'Weekend wholesale discount — up to 15% off',
      body: 'Stock up on Nestlé and Unilever bulk cartons this weekend '
          'before the offer ends.',
      timeLabel: '2 hours ago',
      unread: true,
    ),
    AppNotification(
      id: 'n-3',
      type: NotificationType.lowStock,
      title: 'Low stock alert: Surf Excel Matic Liquid',
      body: 'Only a few cartons left in your usual reorder quantity. '
          'Reorder soon to avoid running out.',
      timeLabel: 'Yesterday',
      unread: false,
    ),
    AppNotification(
      id: 'n-4',
      type: NotificationType.payment,
      title: 'Payment received for order #ND-982340',
      body: 'We\'ve confirmed your JazzCash payment of Rs 112,500 for this '
          'order.',
      timeLabel: '2 days ago',
      unread: false,
      orderId: 'ND-982340',
    ),
    AppNotification(
      id: 'n-5',
      type: NotificationType.system,
      title: 'App update available',
      body: 'Update to the latest version for a smoother checkout '
          'experience and bug fixes.',
      timeLabel: '4 days ago',
      unread: false,
    ),
  ];
}
