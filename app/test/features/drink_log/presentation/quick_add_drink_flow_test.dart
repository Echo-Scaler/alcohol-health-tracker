import 'package:alcohol_health_app/core/theme/app_theme.dart';
import 'package:alcohol_health_app/features/drink_log/data/drink_log_local_store.dart';
import 'package:alcohol_health_app/features/heart_rate/data/heart_rate_local_store.dart';
import 'package:alcohol_health_app/features/home/presentation/home_dashboard_screen.dart';
import 'package:alcohol_health_app/features/sleep/data/sleep_local_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/drink_log_test_fakes.dart';
import '../../../helpers/health_test_fakes.dart';

void main() {
  Widget buildSubject(InMemoryDrinkLogLocalStore store) {
    return ProviderScope(
      overrides: [
        drinkLogLocalStoreProvider.overrideWithValue(store),
        sleepLocalStoreProvider.overrideWithValue(InMemorySleepLocalStore()),
        heartRateLocalStoreProvider
            .overrideWithValue(InMemoryHeartRateLocalStore()),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        home: const HomeDashboardScreen(),
      ),
    );
  }

  group('Quick-Add Drink Log Flow (SQLite Offline-First)', () {
    testWidgets(
      '3-tap preset logs drink, updates dashboard, supports edit and delete',
      (tester) async {
        final store = InMemoryDrinkLogLocalStore();

        await tester.pumpWidget(buildSubject(store));
        await tester.pumpAndSettle();

        expect(find.text('0.0 g'), findsOneWidget);
        expect(find.byKey(const Key('empty_drink_logs_card')), findsOneWidget);

        // Tap 1: Open Quick-Add sheet
        await tester.tap(find.byKey(const Key('log_drink_fab')));
        await tester.pumpAndSettle();

        // Tap 2: Select Beer 350ml 5% preset
        await tester.tap(find.byKey(const Key('preset_beer_350')));
        await tester.pumpAndSettle();

        expect(
          find.text('13.8 g · 1.4 WHO drinks'),
          findsOneWidget,
        );

        // Tap 3: Save Drink
        await tester.ensureVisible(find.byKey(const Key('save_drink_button')));
        await tester.tap(find.byKey(const Key('save_drink_button')));
        await tester.pumpAndSettle();

        expect(find.text('13.8 g'), findsAtLeastNWidgets(1));
        expect(find.text('1.4 WHO drinks (10g unit)'), findsOneWidget);
        expect(find.text('Beer (350ml)'), findsOneWidget);

        // Tap saved drink item to edit volume to 500ml
        await tester.ensureVisible(find.text('Beer (350ml)'));
        await tester.tap(find.text('Beer (350ml)'));
        await tester.pumpAndSettle();

        await tester.enterText(
          find.byKey(const Key('drink_volume_field')),
          '500',
        );
        await tester.pumpAndSettle();
        expect(find.text('19.7 g · 2.0 WHO drinks'), findsOneWidget);

        await tester.ensureVisible(find.byKey(const Key('save_drink_button')));
        await tester.tap(find.byKey(const Key('save_drink_button')));
        await tester.pumpAndSettle();

        expect(find.text('19.7 g'), findsAtLeastNWidgets(1));

        // Tap saved drink item to delete
        await tester.ensureVisible(find.text('Beer (350ml)'));
        await tester.tap(find.text('Beer (350ml)'));
        await tester.pumpAndSettle();

        await tester.ensureVisible(
          find.byKey(const Key('delete_drink_button')),
        );
        await tester.tap(find.byKey(const Key('delete_drink_button')));
        await tester.pumpAndSettle();

        expect(find.text('0.0 g'), findsOneWidget);
        expect(find.byKey(const Key('empty_drink_logs_card')), findsOneWidget);
      },
    );

    testWidgets('validates invalid volume and ABV before saving',
        (tester) async {
      final store = InMemoryDrinkLogLocalStore();

      await tester.pumpWidget(buildSubject(store));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('log_drink_fab')));
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('drink_volume_field')), '0');
      await tester.enterText(find.byKey(const Key('drink_abv_field')), '150');

      await tester.ensureVisible(find.byKey(const Key('save_drink_button')));
      await tester.tap(find.byKey(const Key('save_drink_button')));
      await tester.pumpAndSettle();

      expect(find.text('Please enter a drink name.'), findsOneWidget);
      expect(find.text('Enter 1–5000 ml.'), findsOneWidget);
      expect(find.text('Enter 0–100%.'), findsOneWidget);
      expect(store.allRawLogs, isEmpty);
    });
  });
}
