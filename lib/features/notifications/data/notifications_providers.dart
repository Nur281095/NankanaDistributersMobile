import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/session_controller.dart';
import '../../../core/network/network_providers.dart';
import 'notifications_api.dart';

final notificationsApiProvider = Provider<NotificationsApi>((ref) {
  return NotificationsApi(ref.watch(apiClientProvider));
});

/// Unread inbox count for bell / account dots.
final unreadCountProvider = NotifierProvider<UnreadCountController, int>(
  UnreadCountController.new,
);

class UnreadCountController extends Notifier<int> {
  @override
  int build() => 0;

  Future<void> refresh() async {
    final session = ref.read(sessionControllerProvider);
    if (!session.isAuthenticated) {
      state = 0;
      return;
    }
    try {
      final count = await ref.read(notificationsApiProvider).unreadCount();
      if (ref.mounted &&
          ref.read(sessionControllerProvider).token == session.token) {
        state = count;
      }
    } catch (_) {
      // Keep last known count on transient failures.
    }
  }

  void setCount(int count) {
    state = count < 0 ? 0 : count;
  }

  void clear() {
    state = 0;
  }

  void decrement([int by = 1]) {
    final next = state - by;
    state = next < 0 ? 0 : next;
  }
}
