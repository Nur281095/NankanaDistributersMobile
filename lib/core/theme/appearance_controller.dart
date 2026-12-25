import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _preferenceKey = 'appearance.theme_mode';

abstract interface class AppearanceStore {
  Future<String?> read();
  Future<void> write(String value);
}

class PreferencesAppearanceStore implements AppearanceStore {
  final SharedPreferencesAsync _preferences = SharedPreferencesAsync();

  @override
  Future<String?> read() => _preferences.getString(_preferenceKey);

  @override
  Future<void> write(String value) =>
      _preferences.setString(_preferenceKey, value);
}

final appearanceStoreProvider = Provider<AppearanceStore>(
  (ref) => PreferencesAppearanceStore(),
);
final initialAppearanceProvider = Provider<ThemeMode>((ref) => ThemeMode.light);
final appearanceProvider = NotifierProvider<AppearanceController, ThemeMode>(
  AppearanceController.new,
);

Future<ThemeMode> loadAppearance([AppearanceStore? store]) async {
  try {
    return await (store ?? PreferencesAppearanceStore()).read() == 'dark'
        ? ThemeMode.dark
        : ThemeMode.light;
  } catch (_) {
    return ThemeMode.light;
  }
}

class AppearanceController extends Notifier<ThemeMode> {
  Future<void> _writes = Future.value();

  @override
  ThemeMode build() => ref.watch(initialAppearanceProvider);

  void select(ThemeMode mode) {
    if (mode != ThemeMode.light && mode != ThemeMode.dark) return;
    state = mode;
    final store = ref.read(appearanceStoreProvider);
    _writes = _writes
        .then((_) => store.write(mode == ThemeMode.dark ? 'dark' : 'light'))
        .catchError((Object _) {});
    unawaited(_writes);
  }
}
