import 'dart:async';

import 'package:alcohol_health_app/core/theme/app_theme.dart';
import 'package:alcohol_health_app/features/drink_log/data/drink_log_local_store.dart';
import 'package:alcohol_health_app/features/drink_log/domain/drink_log.dart';
import 'package:alcohol_health_app/features/home/presentation/home_dashboard_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/drink_log_test_fakes.dart';

class _PendingDrinkLogLocalStore implements DrinkLogLocalStore {
  final Completer<List<DrinkLog>> _completer = Completer<List<DrinkLog>>();

  @override
  Future<List<DrinkLog>> fetchActiveLogs() => _completer.future;

  @override
  Future<void> markDeleted({
    required String id,
    required DateTime updatedAtUtc,
  }) async {}

  @override
  Future<void> upsertLog(DrinkLog log) async {}
}

class _ThrowingDrinkLogLocalStore implements DrinkLogLocalStore {
  @override
  Future<List<DrinkLog>> fetchActiveLogs() async {
    throw Exception('SQLite load error');
  }

  @override
  Future<void> markDeleted({
    required String id,
    required DateTime updatedAtUtc,
  }) async {}

  @override
  Future<void> upsertLog(DrinkLog log) async {}
}

void main() {
  List<DrinkLog> sampleTodayLogs() {
    final nowUtc = DateTime.now().toUtc();
    return [
      DrinkLog(
        id: 'sample-1',
        drinkName: 'Craft Lager',
        category: 'beer',
        volumeMl: 350,
        abvPercent: 5.0,
        pureAlcoholGrams: 13.81,
        consumedAt: nowUtc,
        syncStatus: 'pending',
        isDeleted: false,
        createdAt: nowUtc,
        updatedAt: nowUtc,
      ),
      DrinkLog(
        id: 'sample-2',
        drinkName: 'Pinot Noir',
        category: 'wine',
        volumeMl: 150,
        abvPercent: 12.0,
        pureAlcoholGrams: 14.20,
        consumedAt: nowUtc,
        syncStatus: 'pending',
        isDeleted: false,
        createdAt: nowUtc,
        updatedAt: nowUtc,
      ),
    ];
  }

  Widget buildSubject({
    required DrinkLogLocalStore store,
  }) {
    return ProviderScope(
      retry: (retryCount, error) => null,
      overrides: [
        drinkLogLocalStoreProvider.overrideWithValue(store),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        home: const HomeDashboardScreen(),
      ),
    );
  }

  group('HomeDashboardScreen', () {
    testWidgets(
      'renders populated Bento cards with accurate pure alcohol and WHO standard drinks',
      (tester) async {
        final store = InMemoryDrinkLogLocalStore(sampleTodayLogs());

        await tester.pumpWidget(buildSubject(store: store));
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('alcohol_hero_card')), findsOneWidget);
        // 13.81g + 14.20g = 28.01g -> 28.0 g, 2.8 WHO drinks
        expect(find.text('28.0 g'), findsOneWidget);
        expect(find.text('2.8 WHO drinks (10g unit)'), findsOneWidget);
        expect(find.text('7h 20m'), findsOneWidget);
        expect(find.text('62 bpm'), findsOneWidget);
        expect(find.text('Craft Lager'), findsOneWidget);
        expect(find.text('Pinot Noir'), findsOneWidget);
        expect(find.byKey(const Key('non_medical_disclaimer')), findsOneWidget);
      },
    );

    testWidgets('renders empty state with actionable Log Drink CTA',
        (tester) async {
      final store = InMemoryDrinkLogLocalStore();

      await tester.pumpWidget(buildSubject(store: store));
      await tester.pumpAndSettle();

      expect(find.text('0.0 g'), findsOneWidget);
      expect(find.byKey(const Key('empty_drink_logs_card')), findsOneWidget);
      expect(find.text('No drinks logged today'), findsOneWidget);
      expect(find.byKey(const Key('empty_log_drink_button')), findsOneWidget);
    });

    testWidgets('renders loading skeleton without errors', (tester) async {
      await tester.pumpWidget(
        buildSubject(store: _PendingDrinkLogLocalStore()),
      );
      await tester.pump();

      expect(find.byKey(const Key('home_dashboard_skeleton')), findsOneWidget);
    });

    testWidgets('renders error state when local store throws', (tester) async {
      await tester.pumpWidget(
        buildSubject(store: _ThrowingDrinkLogLocalStore()),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('home_dashboard_error_card')), findsOneWidget);
      expect(
        find.byKey(const Key('home_dashboard_retry_button')),
        findsOneWidget,
      );
    });

    testWidgets(
      'renders cleanly on narrow mobile viewport (360x780) without overflow',
      (tester) async {
        tester.view.physicalSize = const Size(360, 780);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final store = InMemoryDrinkLogLocalStore(sampleTodayLogs());
        await tester.pumpWidget(buildSubject(store: store));
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('alcohol_hero_card')), findsOneWidget);
        expect(find.byKey(const Key('sleep_bento_card')), findsOneWidget);
        expect(find.byKey(const Key('heart_rate_bento_card')), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  });
}
