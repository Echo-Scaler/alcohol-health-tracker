import 'package:alcohol_health_app/app.dart';
import 'package:alcohol_health_app/core/network/dio_client.dart';
import 'package:alcohol_health_app/core/storage/secure_token_storage.dart';
import 'package:alcohol_health_app/features/drink_log/data/drink_log_local_store.dart';
import 'package:alcohol_health_app/features/drink_log/domain/drink_log.dart';
import 'package:alcohol_health_app/features/heart_rate/data/heart_rate_local_store.dart';
import 'package:alcohol_health_app/features/heart_rate/domain/heart_rate_record.dart';
import 'package:alcohol_health_app/features/sleep/data/sleep_local_store.dart';
import 'package:alcohol_health_app/features/sleep/domain/sleep_record.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/auth_test_fakes.dart';
import '../../../helpers/drink_log_test_fakes.dart';
import '../../../helpers/health_test_fakes.dart';

void main() {
  Future<void> pumpAuthenticatedApp(
    WidgetTester tester, {
    required InMemoryDrinkLogLocalStore drinkStore,
    required InMemorySleepLocalStore sleepStore,
    required InMemoryHeartRateLocalStore heartRateStore,
    Size surfaceSize = const Size(412, 892),
  }) async {
    tester.view.physicalSize = surfaceSize;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final tokenStorage = InMemoryTokenStorage('valid-token');
    final adapter = FakeHttpClientAdapter((options) {
      if (options.path == '/auth/me') {
        return (
          statusCode: 200,
          body: {
            'user': {
              'id': 1,
              'name': 'Aung',
              'email': 'aung@example.com',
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
          drinkLogLocalStoreProvider.overrideWithValue(drinkStore),
          sleepLocalStoreProvider.overrideWithValue(sleepStore),
          heartRateLocalStoreProvider.overrideWithValue(heartRateStore),
        ],
        child: const AlcoholHealthApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('switches between Home and History tabs and toggles 7D / 30D', (
    tester,
  ) async {
    final nowUtc = DateTime.now().toUtc();
    final drinkStore = InMemoryDrinkLogLocalStore([
      DrinkLog(
        id: 'd-recent',
        drinkName: 'Craft Beer',
        category: 'beer',
        volumeMl: 350,
        abvPercent: 5.0,
        pureAlcoholGrams: 13.81,
        consumedAt: nowUtc,
        syncStatus: 'synced',
        isDeleted: false,
        createdAt: nowUtc,
        updatedAt: nowUtc,
      ),
      DrinkLog(
        id: 'd-14d',
        drinkName: 'Red Wine',
        category: 'wine',
        volumeMl: 150,
        abvPercent: 12.0,
        pureAlcoholGrams: 14.2,
        consumedAt: nowUtc.subtract(const Duration(days: 14)),
        syncStatus: 'synced',
        isDeleted: false,
        createdAt: nowUtc,
        updatedAt: nowUtc,
      ),
    ]);
    final sleepStore = InMemorySleepLocalStore();
    final hrStore = InMemoryHeartRateLocalStore();

    await pumpAuthenticatedApp(
      tester,
      drinkStore: drinkStore,
      sleepStore: sleepStore,
      heartRateStore: hrStore,
    );

    expect(find.byKey(const Key('app_bottom_navigation_bar')), findsOneWidget);
    expect(find.byKey(const Key('nav_tab_history')), findsOneWidget);

    await tester.tap(find.byKey(const Key('nav_tab_history')));
    await tester.pumpAndSettle();

    expect(find.text('History & Trends'), findsOneWidget);
    final totalBefore = tester.widget<Text>(
      find.byKey(const Key('history_total_alcohol_value')),
    );
    expect(totalBefore.data, '13.8 g');

    await tester.tap(find.text('Last 30 Days'));
    await tester.pumpAndSettle();

    final totalAfter = tester.widget<Text>(
      find.byKey(const Key('history_total_alcohol_value')),
    );
    expect(totalAfter.data, '28.0 g');
    expect(find.text('Red Wine'), findsOneWidget);
  });

  testWidgets(
      'filters timeline, resets empty filter, edits Sleep, and deletes Heart Rate on 360x780',
      (tester) async {
    final nowUtc = DateTime.now().toUtc();
    final sleepStore = InMemorySleepLocalStore([
      SleepRecord(
        id: 'sleep-1',
        sleepStartAt: nowUtc.subtract(const Duration(hours: 7)),
        sleepEndAt: nowUtc,
        durationMinutes: 420,
        qualityRating: 4,
        syncStatus: 'synced',
        isDeleted: false,
        createdAt: nowUtc,
        updatedAt: nowUtc,
      ),
    ]);
    final hrStore = InMemoryHeartRateLocalStore([
      HeartRateRecord(
        id: 'hr-1',
        bpm: 64,
        context: 'resting',
        measuredAt: nowUtc,
        syncStatus: 'synced',
        isDeleted: false,
        createdAt: nowUtc,
        updatedAt: nowUtc,
      ),
    ]);
    final drinkStore = InMemoryDrinkLogLocalStore();

    await pumpAuthenticatedApp(
      tester,
      drinkStore: drinkStore,
      sleepStore: sleepStore,
      heartRateStore: hrStore,
      surfaceSize: const Size(360, 780),
    );

    await tester.tap(find.byKey(const Key('nav_tab_history')));
    await tester.pumpAndSettle();

    // Filter to Drinks -> empty state with Reset filter recovery CTA
    final drinksChip = find.byKey(const Key('history_filter_drinks'));
    await tester.ensureVisible(drinksChip);
    await tester.tap(drinksChip);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('history_empty_state_card')), findsOneWidget);
    final resetBtn = find.byKey(const Key('history_reset_filter_button'));
    await tester.ensureVisible(resetBtn);
    await tester.tap(resetBtn);
    await tester.pumpAndSettle();

    // Tap Sleep entry -> Edit Sleep sheet -> change to 8h 00m preset & save
    final sleepRow = find.byKey(const Key('history_entry_sleep_sleep-1'));
    await tester.ensureVisible(sleepRow);
    await tester.tap(sleepRow);
    await tester.pumpAndSettle();

    expect(find.text('Edit Sleep'), findsOneWidget);
    await tester.tap(find.byKey(const Key('sleep_preset_8h')));
    await tester.pumpAndSettle();
    final saveSleepBtn = find.byKey(const Key('save_sleep_button'));
    await tester.ensureVisible(saveSleepBtn);
    await tester.tap(saveSleepBtn);
    await tester.pumpAndSettle();

    final updatedSleep = await sleepStore.findById('sleep-1');
    expect(updatedSleep?.durationMinutes, 480);
    expect(updatedSleep?.syncStatus, 'pending');

    // Tap Heart Rate entry -> Edit Heart Rate sheet -> Delete
    final hrRow = find.byKey(const Key('history_entry_hr_hr-1'));
    await tester.ensureVisible(hrRow);
    await tester.tap(hrRow);
    await tester.pumpAndSettle();

    expect(find.text('Edit Heart Rate'), findsOneWidget);
    final deleteHrBtn = find.byKey(const Key('delete_heart_rate_button'));
    await tester.ensureVisible(deleteHrBtn);
    await tester.tap(deleteHrBtn);
    await tester.pumpAndSettle();

    final deletedHr = await hrStore.findById('hr-1');
    expect(deletedHr?.isDeleted, isTrue);
    expect(deletedHr?.syncStatus, 'pending');
    expect(tester.takeException(), isNull);
  });
}
