import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/auth/session_controller.dart';
import '../../core/network/network_providers.dart';
import 'loyalty_api.dart';
import 'models.dart';

final loyaltyApiProvider = Provider<LoyaltyApi>((ref) {
  return LoyaltyApi(
    ref.watch(apiClientProvider),
    ref.watch(appConfigProvider),
  );
});

/// Who the loyalty data belongs to; null for guests and customers. Everything
/// below is keyed on it, so logout or a status change drops the old data.
final loyaltySessionKeyProvider = Provider<(String, int, String)?>((ref) {
  return ref.watch(
    sessionControllerProvider.select((session) {
      final user = session.user;
      if (!session.isAuthenticated || user == null || user.isCustomer) {
        return null;
      }
      return (session.token!, user.id, user.shopVerificationStatus);
    }),
  );
});

/// Invalidate to refetch the balance.
final loyaltySummaryProvider = FutureProvider.autoDispose
    .family<LoyaltySummary?, (String, int, String)>(
      (ref, _) => ref.watch(loyaltyApiProvider).summary(),
      retry: (_, _) => null,
    );

/// Current summary; null data when there is nothing to show.
final loyaltyProvider = Provider.autoDispose<AsyncValue<LoyaltySummary?>>((
  ref,
) {
  final key = ref.watch(loyaltySessionKeyProvider);
  if (key == null) return const AsyncData(null);
  return ref.watch(loyaltySummaryProvider(key));
});

final loyaltyRewardsProvider = FutureProvider.autoDispose<List<LoyaltyReward>>((
  ref,
) async {
  if (ref.watch(loyaltySessionKeyProvider) == null) return const [];
  return ref.watch(loyaltyApiProvider).rewards();
}, retry: (_, _) => null);

class LoyaltyHistory {
  const LoyaltyHistory({
    this.entries = const [],
    this.page = 1,
    this.hasMore = false,
    this.loadingMore = false,
    this.loadMoreError,
  });

  final List<LoyaltyEntry> entries;
  final int page;
  final bool hasMore;
  final bool loadingMore;
  final Object? loadMoreError;
}

final loyaltyHistoryProvider =
    AsyncNotifierProvider.autoDispose<LoyaltyHistoryController, LoyaltyHistory>(
      LoyaltyHistoryController.new,
      retry: (_, _) => null,
    );

class LoyaltyHistoryController extends AsyncNotifier<LoyaltyHistory> {
  @override
  Future<LoyaltyHistory> build() async {
    if (ref.watch(loyaltySessionKeyProvider) == null) {
      return const LoyaltyHistory();
    }
    final result = await ref.watch(loyaltyApiProvider).history();
    return LoyaltyHistory(entries: result.items, hasMore: result.hasMorePages);
  }

  Future<void> loadMore() async {
    final current = state.value;
    if (current == null || !current.hasMore || current.loadingMore) return;
    // A refresh replaces the ref, which makes this request stale.
    final request = ref;
    state = AsyncData(
      LoyaltyHistory(
        entries: current.entries,
        page: current.page,
        hasMore: true,
        loadingMore: true,
      ),
    );
    try {
      final result = await ref
          .read(loyaltyApiProvider)
          .history(page: current.page + 1);
      if (!request.mounted) return;
      state = AsyncData(
        LoyaltyHistory(
          entries: [...current.entries, ...result.items],
          page: current.page + 1,
          hasMore: result.hasMorePages,
        ),
      );
    } catch (error) {
      if (!request.mounted) return;
      state = AsyncData(
        LoyaltyHistory(
          entries: current.entries,
          page: current.page,
          hasMore: true,
          loadMoreError: error,
        ),
      );
    }
  }
}
