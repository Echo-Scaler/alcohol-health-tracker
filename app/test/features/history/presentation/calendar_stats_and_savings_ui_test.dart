import 'package:alcohol_health_app/core/theme/app_theme.dart';
import 'package:alcohol_health_app/features/drink_log/data/drink_log_local_store.dart';
import 'package:alcohol_health_app/features/drink_log/domain/drink_log.dart';
import 'package:alcohol_health_app/features/goals/data/goal_local_store.dart';
import 'package:alcohol_health_app/features/heart_rate/data/heart_rate_local_store.dart';
import 'package:alcohol_health_app/features/history/presentation/history_trends_screen.dart';
import 'package:alcohol_health_app/features/sleep/data/sleep_local_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/drink_log_test_fakes.dart';
import '../../../helpers/health_test_fakes.dart';

void main() {
  testWidgets(
      'HistoryTrendsScreen renders Calendar Heatmap, Month-over-Month Stats, Financial Savings & Search at 360x780',
      (tester) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final now = DateTime.now();
    final drinkStore = InMemoryDrinkLogLocalStore();
    await drinkStore.upsertLog(
      DrinkLog(
        id: 'log-1',
        drinkName: 'Asahi Super Dry',
        category: 'beer',
        volumeMl: 350,
        abvPercent: 5.0,
        pureAlcoholGrams: 13.8,
        costAmount: 500,
        consumedAt: now.toUtc(),
        syncStatus: 'synced',
        isDeleted: false,
        createdAt: now.toUtc(),
        updatedAt: now.toUtc(),
      ),
    );
    final sleepStore = InMemorySleepLocalStore();
    final hrStore = InMemoryHeartRateLocalStore();
    final goalStore = InMemoryGoalLocalStore();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          drinkLogLocalStoreProvider.overrideWithValue(drinkStore),
          sleepLocalStoreProvider.overrideWithValue(sleepStore),
          heartRateLocalStoreProvider.overrideWithValue(hrStore),
          goalLocalStoreProvider.overrideWithValue(goalStore),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          home: const HistoryTrendsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('monthly_calendar_heatmap_card')), findsOneWidget);
    expect(find.byKey(const Key('alcohol_statistics_bento_card')), findsOneWidget);
    expect(find.byKey(const Key('financial_savings_bento_card')), findsOneWidget);

    // Edit savings goal
    final editSavings = find.byKey(const Key('edit_savings_goal_button'));
    await tester.ensureVisible(editSavings);
    await tester.pumpAndSettle();
    await tester.tap(editSavings);
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('savings_avg_spend_field')),
      '1500',
    );
    await tester.enterText(
      find.byKey(const Key('savings_monthly_goal_field')),
      '15000',
    );
    await tester.tap(find.byKey(const Key('save_savings_goal_button')));
    await tester.pumpAndSettle();

    expect(find.textContaining('Savings Goal:'), findsOneWidget);

    // Search timeline for Asahi
    final searchField = find.byKey(const Key('history_search_field'));
    await tester.ensureVisible(searchField);
    await tester.pumpAndSettle();
    await tester.enterText(searchField, 'Asahi');
    await tester.pumpAndSettle();

    expect(find.text('Asahi Super Dry'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
