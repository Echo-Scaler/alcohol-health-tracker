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
  Widget buildSubject({
    required InMemorySleepLocalStore sleepStore,
    required InMemoryHeartRateLocalStore hrStore,
  }) {
    return ProviderScope(
      overrides: [
        drinkLogLocalStoreProvider
            .overrideWithValue(InMemoryDrinkLogLocalStore()),
        sleepLocalStoreProvider.overrideWithValue(sleepStore),
        heartRateLocalStoreProvider.overrideWithValue(hrStore),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        home: const HomeDashboardScreen(),
      ),
    );
  }

  group('Bento Card Quick-Log Flows (Sleep & Heart Rate)', () {
    testWidgets(
      'tapping Sleep & Heart Rate Bento cards logs records and updates Home live',
      (tester) async {
        final sleepStore = InMemorySleepLocalStore();
        final hrStore = InMemoryHeartRateLocalStore();

        await tester.pumpWidget(
          buildSubject(sleepStore: sleepStore, hrStore: hrStore),
        );
        await tester.pumpAndSettle();

        expect(find.text('Tap to log sleep'), findsOneWidget);
        expect(find.text('Tap to log BPM'), findsOneWidget);

        // Tap Sleep Bento Card -> select 8h preset -> Save
        await tester.tap(find.byKey(const Key('sleep_bento_card')));
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('sleep_preset_8h')));
        await tester.pumpAndSettle();
        expect(find.text('8h 00m'), findsAtLeastNWidgets(1));

        await tester.ensureVisible(find.byKey(const Key('save_sleep_button')));
        await tester.tap(find.byKey(const Key('save_sleep_button')));
        await tester.pumpAndSettle();

        expect(find.text('8h 00m'), findsOneWidget);
        expect(find.text('Quality 4/5'), findsOneWidget);

        // Tap Heart Rate Bento Card -> select 68 bpm & Post-Drink -> Save
        await tester.tap(find.byKey(const Key('heart_rate_bento_card')));
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('hr_preset_68')));
        await tester.tap(find.byKey(const Key('hr_context_post_drink')));
        await tester.pumpAndSettle();

        await tester.ensureVisible(
          find.byKey(const Key('save_heart_rate_button')),
        );
        await tester.tap(find.byKey(const Key('save_heart_rate_button')));
        await tester.pumpAndSettle();

        expect(find.text('68 bpm'), findsOneWidget);
        expect(find.textContaining('Post-Drink'), findsOneWidget);
      },
    );

    testWidgets('validates out-of-range BPM before saving', (tester) async {
      final hrStore = InMemoryHeartRateLocalStore();

      await tester.pumpWidget(
        buildSubject(
          sleepStore: InMemorySleepLocalStore(),
          hrStore: hrStore,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('heart_rate_bento_card')));
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('hr_bpm_field')), '260');
      await tester.ensureVisible(
        find.byKey(const Key('save_heart_rate_button')),
      );
      await tester.tap(find.byKey(const Key('save_heart_rate_button')));
      await tester.pumpAndSettle();

      expect(
        find.text('Enter a valid heart rate between 30 and 250 bpm.'),
        findsOneWidget,
      );
      expect(hrStore.allRawRecords, isEmpty);
    });
  });
}
