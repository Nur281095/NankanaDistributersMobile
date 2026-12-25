import 'package:shared_preferences/shared_preferences.dart';

/// Local-only recent search terms (no backend).
class RecentSearchesStore {
  RecentSearchesStore({SharedPreferences? prefs}) : _prefs = prefs;

  static const _key = 'catalog_recent_searches';
  static const _maxItems = 6;

  SharedPreferences? _prefs;

  Future<SharedPreferences> _ensurePrefs() async {
    return _prefs ??= await SharedPreferences.getInstance();
  }

  Future<List<String>> load() async {
    final prefs = await _ensurePrefs();
    return List<String>.from(prefs.getStringList(_key) ?? const []);
  }

  Future<List<String>> add(String raw) async {
    final term = raw.trim();
    if (term.length < 2) return load();

    final prefs = await _ensurePrefs();
    final next = [
      term,
      ...((prefs.getStringList(_key) ?? const [])
          .where((item) => item.toLowerCase() != term.toLowerCase())),
    ].take(_maxItems).toList();

    await prefs.setStringList(_key, next);
    return next;
  }

  Future<void> clear() async {
    final prefs = await _ensurePrefs();
    await prefs.remove(_key);
  }
}
