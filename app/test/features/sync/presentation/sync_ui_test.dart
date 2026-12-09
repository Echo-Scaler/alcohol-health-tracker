import 'package:alcohol_health_app/core/network/dio_client.dart';
import 'package:alcohol_health_app/core/storage/secure_token_storage.dart';
import 'package:alcohol_health_app/core/theme/app_theme.dart';
import 'package:alcohol_health_app/features/check_in/data/check_in_local_store.dart';
import 'package:alcohol_health_app/features/drink_log/data/drink_log_local_store.dart';
import 'package:alcohol_health_app/features/drink_log/domain/drink_log.dart';
import 'package:alcohol_health_app/features/goals/data/goal_local_store.dart';
import 'package:alcohol_health_app/features/heart_rate/data/heart_rate_local_store.dart';
import 'package:alcohol_health_app/features/home/presentation/home_dashboard_screen.dart';
import 'package:alcohol_health_app/features/sleep/data/sleep_local_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/auth_test_fakes.dart';
import '../../../helpers/drink_log_test_fakes.dart';
import '../../../helpers/health_test_fakes.dart';

void main() {
  testWidgets(
    'SyncStatusPill shows Pending count and updates to Synced on tap',
    (tester) async {
      final nowUtc = DateTime.now().toUtc();
      const id = '55555555-5555-4555-8555-555555555555';
      final drinkStore = InMemoryDrinkLogLocalStore([
        DrinkLog(
          id: id,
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
      ]);

      final adapter = FakeHttpClientAdapter((options) {
        if (options.method == 'POST' && options.path == '/drink-logs') {
          return (
            statusCode: 201,
            body: {
              'data': {
                'id': id,
                'drink_name': 'Craft Lager',
                'category': 'beer',
                'volume_ml': 350,
                'abv_percent': 5.0,
                'pure_alcohol_g': 13.81,
                'consumed_at': nowUtc.toIso8601String(),
                'note': null,
                'created_at': nowUtc.toIso8601String(),
                'updated_at': nowUtc.toIso8601String(),
                'deleted_at': null,
              },
            },
          );
        }
        return (statusCode: 200, body: {'data': <dynamic>[]});
      });

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            tokenStorageProvider.overrideWithValue(InMemoryTokenStorage('tok')),
            drinkLogLocalStoreProvider.overrideWithValue(drinkStore),
            sleepLocalStoreProvider
                .overrideWithValue(InMemorySleepLocalStore()),
            heartRateLocalStoreProvider
                .overrideWithValue(InMemoryHeartRateLocalStore()),
            goalLocalStoreProvider.overrideWithValue(InMemoryGoalLocalStore()),
            checkInLocalStoreProvider
                .overrideWithValue(InMemoryCheckInLocalStore()),
          ],
          child: _SyncAdapterBootstrap(
            adapter: adapter,
            child: MaterialApp(
              theme: AppTheme.light,
              home: const HomeDashboardScreen(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('sync_status_pill')), findsOneWidget);
      expect(find.text('Pending (1)'), findsOneWidget);

      await tester.tap(find.byKey(const Key('sync_status_pill')));
      await tester.pumpAndSettle();

      expect(find.text('Synced'), findsOneWidget);
      expect((await drinkStore.findById(id))!.syncStatus, 'synced');
    },
  );
}

class _SyncAdapterBootstrap extends ConsumerWidget {
  const _SyncAdapterBootstrap({
    required this.adapter,
    required this.child,
  });

  final FakeHttpClientAdapter adapter;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.read(dioProvider).httpClientAdapter = adapter;
    return child;
  }
}
