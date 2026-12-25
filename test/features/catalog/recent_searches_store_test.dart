import 'package:flutter_test/flutter_test.dart';
import 'package:nankana_distributers_mobile/features/catalog/data/recent_searches_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('add de-dupes case-insensitively and caps at 6', () async {
    final prefs = await SharedPreferences.getInstance();
    final store = RecentSearchesStore(prefs: prefs);

    await store.add('Milk');
    await store.add('bread');
    await store.add('milk');
    await store.add('tea');
    await store.add('rice');
    await store.add('oil');
    await store.add('soap');
    final recent = await store.add('flour');

    expect(recent.first, 'flour');
    expect(recent, isNot(contains('Milk')));
    expect(recent, contains('milk'));
    expect(recent, hasLength(6));
  });

  test('clear removes all terms', () async {
    final prefs = await SharedPreferences.getInstance();
    final store = RecentSearchesStore(prefs: prefs);
    await store.add('nido');
    await store.clear();
    expect(await store.load(), isEmpty);
  });
}
