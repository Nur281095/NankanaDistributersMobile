import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/network_providers.dart';
import 'address_api.dart';

final addressApiProvider = Provider<AddressApi>((ref) {
  return AddressApi(ref.watch(apiClientProvider));
});
