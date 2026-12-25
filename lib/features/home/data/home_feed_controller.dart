import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/session_controller.dart';
import '../../../core/network/network_providers.dart';
import '../../../core/settings/app_settings_controller.dart';
import '../models/home_models.dart';
import 'home_api.dart';

final homeApiProvider = Provider<HomeApi>((ref) {
  return HomeApi(
    client: ref.watch(apiClientProvider),
    config: ref.watch(appConfigProvider),
  );
});

/// Loads and refreshes the CMS home feed.
class HomeFeedController extends AsyncNotifier<List<HomeSection>> {
  @override
  Future<List<HomeSection>> build() {
    // Prices depend on who is asking: drop the cached feed when that changes.
    ref.watch(
      sessionControllerProvider.select(
        (s) => (
          s.isAuthenticated,
          s.user?.id,
          s.user?.accountType,
          s.user?.shopVerificationStatus,
        ),
      ),
    );
    ref.watch(
      appSettingsProvider.select((s) => s?.shopVerificationRequired == true),
    );
    return ref.read(homeApiProvider).fetchSections();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(homeApiProvider).fetchSections(),
    );
  }
}

final homeFeedControllerProvider =
    AsyncNotifierProvider<HomeFeedController, List<HomeSection>>(
  HomeFeedController.new,
);
