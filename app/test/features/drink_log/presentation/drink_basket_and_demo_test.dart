import 'package:alcohol_health_app/app.dart';
import 'package:alcohol_health_app/core/network/dio_client.dart';
import 'package:alcohol_health_app/core/storage/secure_token_storage.dart';
import 'package:alcohol_health_app/core/theme/theme_mode_controller.dart';
import 'package:alcohol_health_app/features/drink_log/data/drink_log_local_store.dart';
import 'package:alcohol_health_app/features/heart_rate/data/heart_rate_local_store.dart';
import 'package:alcohol_health_app/features/sleep/data/sleep_local_store.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/auth_test_fakes.dart';
import '../../../helpers/drink_log_test_fakes.dart';
import '../../../helpers/health_test_fakes.dart';

class _FakeThemeStore implements ThemePreferenceStore {
  @override
  Future<ThemeMode?> readThemeMode() async => ThemeMode.system;

  @override
  Future<void> saveThemeMode(ThemeMode mode) async {}
}

void main() {
  testWidgets(
      'logs multi-item drink basket with bottle/glass quantities and loads 7-day demo data',
      (tester) async {
    tester.view.physicalSize = const Size(412, 892);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final drinkStore = InMemoryDrinkLogLocalStore();
    final sleepStore = InMemorySleepLocalStore();
    final hrStore = InMemoryHeartRateLocalStore();
    final tokenStorage = InMemoryTokenStorage('valid-token');

    final adapter = FakeHttpClientAdapter((options) {
      if (options.method == 'GET' && options.path == '/auth/me') {
        return (
          statusCode: 200,
          body: {
            'user': {
              'id': 1,
              'name': 'Aung',
              'email': 'aung@example.com',
              'age': 28,
              'avatar_url': null,
              'timezone': 'UTC',
              'standard_drink_g': null,
              'effective_standard_drink_g': 10.0,
            },
          },
        );
      }
      return (statusCode: 200, body: {'data': <Object>[]});
    });

    final dio = Dio(BaseOptions(baseUrl: 'https://test.local/api/v1'))
      ..httpClientAdapter = adapter;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          tokenStorageProvider.overrideWithValue(tokenStorage),
          dioProvider.overrideWithValue(dio),
          themePreferenceStoreProvider.overrideWithValue(_FakeThemeStore()),
          drinkLogLocalStoreProvider.overrideWithValue(drinkStore),
          sleepLocalStoreProvider.overrideWithValue(sleepStore),
          heartRateLocalStoreProvider.overrideWithValue(hrStore),
        ],
        child: const AlcoholHealthApp(),
      ),
    );
    await tester.pumpAndSettle();

    // Home header shows user avatar & 1-tap demo data button when empty
    expect(find.byKey(const Key('home_user_avatar')), findsOneWidget);
    expect(find.byKey(const Key('home_load_demo_data_button')), findsOneWidget);

    // 1. Open Quick-Add Drink Sheet -> select Beer 350ml 5%, increment qty to 2, add to basket
    await tester.tap(find.byKey(const Key('log_drink_fab')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('preset_beer_350')));
    await tester.pumpAndSettle();

    final incBtn = find.byKey(const Key('drink_qty_increment'));
    await tester.ensureVisible(incBtn);
    await tester.tap(incBtn);
    await tester.pumpAndSettle();
    expect(find.text('2'), findsOneWidget);

    final addBasketBtn = find.byKey(const Key('add_to_basket_button'));
    await tester.ensureVisible(addBasketBtn);
    await tester.tap(addBasketBtn);
    await tester.pumpAndSettle();

    expect(find.text('Drink Basket (1)'), findsOneWidget);

    // 2. Select Wine 150ml 12% (qty 1) and save both drinks in one session
    final winePreset = find.byKey(const Key('preset_wine_150'));
    await tester.ensureVisible(winePreset);
    await tester.tap(winePreset);
    await tester.pumpAndSettle();

    final saveBtn = find.byKey(const Key('save_drink_button'));
    await tester.ensureVisible(saveBtn);
    await tester.tap(saveBtn);
    await tester.pumpAndSettle();

    final savedDrinks = await drinkStore.fetchActiveLogs();
    expect(savedDrinks.length, 2);
    expect(savedDrinks.any((d) => d.quantity == 2 && d.pureAlcoholGrams == 27.62), isTrue);
    expect(savedDrinks.any((d) => d.quantity == 1 && d.pureAlcoholGrams == 14.2), isTrue);

    // 3. Navigate to Profile and tap 1-tap Load 7-Day Demo Data
    await tester.tap(find.byKey(const Key('nav_tab_profile')));
    await tester.pumpAndSettle();

    final demoBtn = find.byKey(const Key('profile_load_demo_button'));
    await tester.ensureVisible(demoBtn);
    await tester.tap(demoBtn);
    await tester.pumpAndSettle();

    expect((await drinkStore.fetchActiveLogs()).length, greaterThanOrEqualTo(6));
    expect((await sleepStore.fetchActiveRecords()).length, 5);
    expect((await hrStore.fetchActiveRecords()).length, 4);
    expect(tester.takeException(), isNull);
  });
}
