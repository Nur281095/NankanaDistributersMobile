import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/network_providers.dart';
import 'catalog_api.dart';
import 'recent_searches_store.dart';

final catalogApiProvider = Provider<CatalogApi>((ref) {
  return CatalogApi(
    client: ref.watch(apiClientProvider),
    config: ref.watch(appConfigProvider),
  );
});

final recentSearchesStoreProvider = Provider<RecentSearchesStore>((ref) {
  return RecentSearchesStore();
});
