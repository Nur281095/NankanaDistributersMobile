import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/app_settings.dart';
import '../network/network_providers.dart';
import '../services/settings_api.dart';

/// Cached public settings loaded during bootstrap (and refreshable later).
class AppSettingsController extends Notifier<AppSettings?> {
  @override
  AppSettings? build() => null;

  SettingsApi get _api => ref.read(settingsApiProvider);

  Future<AppSettings> load() async {
    final settings = await _api.fetch();
    state = settings;
    return settings;
  }

  void clear() {
    state = null;
  }
}

final appSettingsControllerProvider =
    NotifierProvider<AppSettingsController, AppSettings?>(
  AppSettingsController.new,
);

/// Convenience read of non-null settings after bootstrap.
final appSettingsProvider = Provider<AppSettings?>((ref) {
  return ref.watch(appSettingsControllerProvider);
});
