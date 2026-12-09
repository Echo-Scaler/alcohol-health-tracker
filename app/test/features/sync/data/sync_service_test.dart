import 'package:alcohol_health_app/core/network/dio_client.dart';
import 'package:alcohol_health_app/core/storage/secure_token_storage.dart';
import 'package:alcohol_health_app/features/check_in/data/check_in_local_store.dart';
import 'package:alcohol_health_app/features/drink_log/data/drink_log_local_store.dart';
import 'package:alcohol_health_app/features/drink_log/domain/drink_log.dart';
import 'package:alcohol_health_app/features/goals/data/goal_local_store.dart';
import 'package:alcohol_health_app/features/heart_rate/data/heart_rate_local_store.dart';
import 'package:alcohol_health_app/features/sleep/data/sleep_local_store.dart';
import 'package:alcohol_health_app/features/sync/data/sync_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/auth_test_fakes.dart';
import '../../../helpers/drink_log_test_fakes.dart';
import '../../../helpers/health_test_fakes.dart';

class _OfflineHttpClientAdapter implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<dynamic>? requestStream,
    Future<void>? cancelFuture,
  ) {
    throw DioException(
      requestOptions: options,
      type: DioExceptionType.connectionError,
      message: 'No internet connection',
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  group('SyncService (Push/Pull + LWW)', () {
    test('pushes pending drink log and persists authoritative server value',
        () async {
      final nowUtc = DateTime.utc(2026, 12, 8, 10, 0);
      final drinkStore = InMemoryDrinkLogLocalStore([
        DrinkLog(
          id: '11111111-1111-4111-8111-111111111111',
          drinkName: 'Beer (350ml)',
          category: 'beer',
          volumeMl: 350,
          abvPercent: 5.0,
          pureAlcoholGrams: 13.80,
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
                'id': '11111111-1111-4111-8111-111111111111',
                'drink_name': 'Beer (350ml)',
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

      final container = ProviderContainer(
        overrides: [
          tokenStorageProvider.overrideWithValue(InMemoryTokenStorage('tok')),
          drinkLogLocalStoreProvider.overrideWithValue(drinkStore),
          sleepLocalStoreProvider.overrideWithValue(InMemorySleepLocalStore()),
          heartRateLocalStoreProvider
              .overrideWithValue(InMemoryHeartRateLocalStore()),
          goalLocalStoreProvider.overrideWithValue(InMemoryGoalLocalStore()),
          checkInLocalStoreProvider
              .overrideWithValue(InMemoryCheckInLocalStore()),
        ],
      );
      addTearDown(container.dispose);

      container.read(dioProvider).httpClientAdapter = adapter;

      final outcome = await container.read(syncServiceProvider).syncAll();
      expect(outcome.isOffline, isFalse);
      expect(outcome.pendingRemaining, 0);

      final saved =
          await drinkStore.findById('11111111-1111-4111-8111-111111111111');
      expect(saved, isNotNull);
      expect(saved!.pureAlcoholGrams, 13.81);
      expect(saved.syncStatus, 'synced');
    });

    test('pushes soft-deleted record via DELETE and marks synced', () async {
      final nowUtc = DateTime.utc(2026, 12, 8, 10, 0);
      const deletedId = '22222222-2222-4222-8222-222222222222';
      final drinkStore = InMemoryDrinkLogLocalStore([
        DrinkLog(
          id: deletedId,
          drinkName: 'Old Beer',
          category: 'beer',
          volumeMl: 350,
          abvPercent: 5.0,
          pureAlcoholGrams: 13.81,
          consumedAt: nowUtc,
          syncStatus: 'pending',
          isDeleted: true,
          createdAt: nowUtc,
          updatedAt: nowUtc,
        ),
      ]);

      var deleteCalled = false;
      final adapter = FakeHttpClientAdapter((options) {
        if (options.method == 'DELETE' &&
            options.path == '/drink-logs/$deletedId') {
          deleteCalled = true;
          return (statusCode: 204, body: <String, dynamic>{});
        }
        return (statusCode: 200, body: {'data': <dynamic>[]});
      });

      final container = ProviderContainer(
        overrides: [
          tokenStorageProvider.overrideWithValue(InMemoryTokenStorage('tok')),
          drinkLogLocalStoreProvider.overrideWithValue(drinkStore),
          sleepLocalStoreProvider.overrideWithValue(InMemorySleepLocalStore()),
          heartRateLocalStoreProvider
              .overrideWithValue(InMemoryHeartRateLocalStore()),
          goalLocalStoreProvider.overrideWithValue(InMemoryGoalLocalStore()),
          checkInLocalStoreProvider
              .overrideWithValue(InMemoryCheckInLocalStore()),
        ],
      );
      addTearDown(container.dispose);

      container.read(dioProvider).httpClientAdapter = adapter;

      final outcome = await container.read(syncServiceProvider).syncAll();
      expect(deleteCalled, isTrue);
      expect(outcome.pendingRemaining, 0);
      expect((await drinkStore.findById(deletedId))!.syncStatus, 'synced');
    });

    test('pulls remote records and applies Last-Write-Wins (LWW)', () async {
      final older = DateTime.utc(2026, 12, 8, 9, 0);
      final newer = DateTime.utc(2026, 12, 8, 11, 0);
      const id = '33333333-3333-4333-8333-333333333333';

      final drinkStore = InMemoryDrinkLogLocalStore([
        DrinkLog(
          id: id,
          drinkName: 'Synced Old Name',
          category: 'wine',
          volumeMl: 150,
          abvPercent: 12.0,
          pureAlcoholGrams: 14.20,
          consumedAt: older,
          syncStatus: 'synced',
          isDeleted: false,
          createdAt: older,
          updatedAt: older,
        ),
      ]);

      final adapter = FakeHttpClientAdapter((options) {
        if (options.method == 'GET' && options.path == '/drink-logs') {
          return (
            statusCode: 200,
            body: {
              'data': [
                {
                  'id': id,
                  'drink_name': 'Updated From Server',
                  'category': 'wine',
                  'volume_ml': 150,
                  'abv_percent': 12.0,
                  'pure_alcohol_g': 14.20,
                  'consumed_at': older.toIso8601String(),
                  'note': null,
                  'created_at': older.toIso8601String(),
                  'updated_at': newer.toIso8601String(),
                  'deleted_at': null,
                },
              ],
            },
          );
        }
        return (statusCode: 200, body: {'data': <dynamic>[]});
      });

      final container = ProviderContainer(
        overrides: [
          tokenStorageProvider.overrideWithValue(InMemoryTokenStorage('tok')),
          drinkLogLocalStoreProvider.overrideWithValue(drinkStore),
          sleepLocalStoreProvider.overrideWithValue(InMemorySleepLocalStore()),
          heartRateLocalStoreProvider
              .overrideWithValue(InMemoryHeartRateLocalStore()),
          goalLocalStoreProvider.overrideWithValue(InMemoryGoalLocalStore()),
          checkInLocalStoreProvider
              .overrideWithValue(InMemoryCheckInLocalStore()),
        ],
      );
      addTearDown(container.dispose);

      container.read(dioProvider).httpClientAdapter = adapter;

      await container.read(syncServiceProvider).syncAll();
      final merged = await drinkStore.findById(id);
      expect(merged!.drinkName, 'Updated From Server');
      expect(merged.syncStatus, 'synced');
    });

    test('handles offline connection error gracefully preserving pending queue',
        () async {
      final nowUtc = DateTime.utc(2026, 12, 8, 10, 0);
      final drinkStore = InMemoryDrinkLogLocalStore([
        DrinkLog(
          id: '44444444-4444-4444-8444-444444444444',
          drinkName: 'Offline Beer',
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

      final container = ProviderContainer(
        overrides: [
          tokenStorageProvider.overrideWithValue(InMemoryTokenStorage('tok')),
          drinkLogLocalStoreProvider.overrideWithValue(drinkStore),
          sleepLocalStoreProvider.overrideWithValue(InMemorySleepLocalStore()),
          heartRateLocalStoreProvider
              .overrideWithValue(InMemoryHeartRateLocalStore()),
          goalLocalStoreProvider.overrideWithValue(InMemoryGoalLocalStore()),
          checkInLocalStoreProvider
              .overrideWithValue(InMemoryCheckInLocalStore()),
        ],
      );
      addTearDown(container.dispose);

      container.read(dioProvider).httpClientAdapter =
          _OfflineHttpClientAdapter();

      final outcome = await container.read(syncServiceProvider).syncAll();
      expect(outcome.isOffline, isTrue);
      expect(outcome.pendingRemaining, 1);
    });
  });
}
