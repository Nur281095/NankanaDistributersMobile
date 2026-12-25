import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nankana_distributers_mobile/core/theme/appearance_controller.dart';
import 'package:nankana_distributers_mobile/core/theme/theme.dart';
import 'package:nankana_distributers_mobile/features/account/account_hub_screen.dart';
import 'package:nankana_distributers_mobile/features/auth/login_screen.dart';
import 'package:nankana_distributers_mobile/core/widgets/navigation/app_top_bar.dart';

class _MemoryStore implements AppearanceStore {
  String? value;
  bool fail = false;
  @override
  Future<String?> read() async {
    if (fail) throw StateError('unavailable');
    return value;
  }

  @override
  Future<void> write(String value) async {
    if (fail) throw StateError('unavailable');
    this.value = value;
  }
}

void main() {
  test(
    'restores dark and safely defaults for missing, invalid or unavailable values',
    () async {
      final store = _MemoryStore();
      expect(await loadAppearance(store), ThemeMode.light);
      store.value = 'unknown';
      expect(await loadAppearance(store), ThemeMode.light);
      store.value = 'dark';
      expect(await loadAppearance(store), ThemeMode.dark);
      store.fail = true;
      expect(await loadAppearance(store), ThemeMode.light);
    },
  );

  testWidgets('guest can switch modes immediately and selection persists', (
    tester,
  ) async {
    final store = _MemoryStore();
    final container = ProviderContainer(
      overrides: [appearanceStoreProvider.overrideWithValue(store)],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: Consumer(
          builder: (context, ref, _) => MaterialApp(
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: ref.watch(appearanceProvider),
            home: const Scaffold(body: AccountHubScreen(isGuest: true)),
          ),
        ),
      ),
    );
    final appearance = find.textContaining('Appearance · Light');
    await tester.ensureVisible(appearance);
    await tester.tap(appearance);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(container.read(appearanceProvider), ThemeMode.dark);
    expect(find.textContaining('Appearance · Dark'), findsOneWidget);
    expect(store.value, 'dark');
    expect(await loadAppearance(store), ThemeMode.dark);
    final element = tester.element(find.textContaining('Appearance · Dark'));
    expect(Theme.of(element).brightness, Brightness.dark);
    expect(AppPalette.of(element).surface, isNot(AppPalette.light.surface));
  });
  test('rapid selections persist the latest choice', () async {
    final store = _MemoryStore();
    final container = ProviderContainer(
      overrides: [appearanceStoreProvider.overrideWithValue(store)],
    );
    addTearDown(container.dispose);
    final controller = container.read(appearanceProvider.notifier);
    controller.select(ThemeMode.dark);
    controller.select(ThemeMode.light);
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);
    expect(container.read(appearanceProvider), ThemeMode.light);
    expect(store.value, 'light');
  });

  testWidgets('appearance is available in the signed-in account menu', (
    tester,
  ) async {
    final container = ProviderContainer(
      overrides: [appearanceStoreProvider.overrideWithValue(_MemoryStore())],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          home: const Scaffold(body: AccountHubScreen()),
        ),
      ),
    );
    final appearance = find.textContaining('Appearance · Light');
    await tester.ensureVisible(appearance);
    await tester.pumpAndSettle();
    expect(appearance, findsOneWidget);
  });
  testWidgets('login fields and navigation use dark colors', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(theme: AppTheme.dark, home: const LoginScreen()),
      ),
    );
    final scaffold = tester.widget<Scaffold>(find.byType(Scaffold).first);
    expect(scaffold.backgroundColor, AppPalette.dark.pageBackgroundCool);
    final textField = tester.widget<TextField>(find.byType(TextField).first);
    expect(textField.decoration?.fillColor, AppPalette.dark.surface);
    expect(textField.style?.color, AppPalette.dark.textInk);
    final topBar = find.byType(AppBackTopBar);
    expect(topBar, findsOneWidget);
  });
}
