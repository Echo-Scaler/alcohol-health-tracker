import 'package:alcohol_health_app/core/network/api_exception.dart';
import 'package:alcohol_health_app/core/network/dio_client.dart';
import 'package:alcohol_health_app/features/check_in/data/check_in_local_store.dart';
import 'package:alcohol_health_app/features/check_in/domain/daily_check_in.dart';
import 'package:alcohol_health_app/features/drink_log/data/drink_log_local_store.dart';
import 'package:alcohol_health_app/features/drink_log/domain/drink_log.dart';
import 'package:alcohol_health_app/features/goals/data/goal_local_store.dart';
import 'package:alcohol_health_app/features/goals/domain/user_goal.dart';
import 'package:alcohol_health_app/features/heart_rate/data/heart_rate_local_store.dart';
import 'package:alcohol_health_app/features/heart_rate/domain/heart_rate_record.dart';
import 'package:alcohol_health_app/features/sleep/data/sleep_local_store.dart';
import 'package:alcohol_health_app/features/sleep/domain/sleep_record.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SyncOutcome {
  const SyncOutcome({
    required this.isOffline,
    required this.pendingRemaining,
    required this.syncedAt,
  });

  final bool isOffline;
  final int pendingRemaining;
  final DateTime syncedAt;
}

/// Offline-first Push/Pull sync engine between local SQLite and Laravel REST API.
///
/// Uses client-generated UUIDs for idempotency, persists authoritative server
/// calculations (`pure_alcohol_g`, `duration_minutes`), and resolves conflicts
/// using Last-Write-Wins (LWW) on UTC `updated_at`.
class SyncService {
  SyncService({
    required this.dio,
    required this.drinkLogStore,
    required this.sleepStore,
    required this.heartRateStore,
    this.goalStore,
    this.checkInStore,
  });

  final Dio dio;
  final DrinkLogLocalStore drinkLogStore;
  final SleepLocalStore sleepStore;
  final HeartRateLocalStore heartRateStore;
  final GoalLocalStore? goalStore;
  final CheckInLocalStore? checkInStore;

  Future<int> countPending() async {
    final results = await Future.wait([
      drinkLogStore.fetchPendingLogs(),
      sleepStore.fetchPendingRecords(),
      heartRateStore.fetchPendingRecords(),
      checkInStore?.fetchPendingCheckIns() ?? Future.value(const <DailyCheckIn>[]),
    ]);
    final localGoal = await goalStore?.fetchGoal();
    final goalPending = (localGoal != null && localGoal.syncStatus == 'pending') ? 1 : 0;
    return results[0].length +
        results[1].length +
        results[2].length +
        results[3].length +
        goalPending;
  }

  Future<SyncOutcome> syncAll() async {
    try {
      await _syncDrinkLogs();
      await _syncSleepRecords();
      await _syncHeartRateRecords();
      if (goalStore != null) {
        await _syncGoal();
      }
      if (checkInStore != null) {
        await _syncDailyCheckIns();
      }

      final remaining = await countPending();
      return SyncOutcome(
        isOffline: false,
        pendingRemaining: remaining,
        syncedAt: DateTime.now().toUtc(),
      );
    } on DioException catch (error) {
      if (_isNetworkUnavailable(error)) {
        final remaining = await countPending();
        return SyncOutcome(
          isOffline: true,
          pendingRemaining: remaining,
          syncedAt: DateTime.now().toUtc(),
        );
      }
      throw ApiException.fromDioException(error);
    }
  }

  bool _isNetworkUnavailable(DioException error) {
    return error.type == DioExceptionType.connectionError ||
        error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.sendTimeout;
  }

  Future<void> _syncDrinkLogs() async {
    final pending = await drinkLogStore.fetchPendingLogs();

    for (final local in pending) {
      if (local.isDeleted) {
        await _pushDelete('/drink-logs/${local.id}');
        await drinkLogStore.upsertLog(local.copyWith(syncStatus: 'synced'));
        continue;
      }

      final payload = {
        'id': local.id,
        'drink_name': local.drinkName,
        'category': local.category,
        'volume_ml': local.volumeMl,
        'quantity': local.quantity,
        'unit_label': local.unitLabel,
        'abv_percent': local.abvPercent,
        'cost_amount': local.costAmount,
        'consumed_at': local.consumedAt.toUtc().toIso8601String(),
        'note': local.note,
      };

      final remoteJson = await _pushUpsert(
        collectionPath: '/drink-logs',
        itemPath: '/drink-logs/${local.id}',
        payload: payload,
      );
      if (remoteJson != null) {
        await drinkLogStore.upsertLog(_drinkLogFromRemote(remoteJson));
      }
    }

    final response = await dio.get<Map<String, dynamic>>(
      '/drink-logs',
      queryParameters: const {'include_deleted': 1, 'per_page': 100},
    );
    final items = response.data?['data'];
    if (items is List) {
      for (final raw in items) {
        if (raw is! Map<String, dynamic>) continue;
        final remote = _drinkLogFromRemote(raw);
        final local = await drinkLogStore.findById(remote.id);
        if (_shouldAcceptRemote(
          localSyncStatus: local?.syncStatus,
          localUpdatedAt: local?.updatedAt,
          remoteUpdatedAt: remote.updatedAt,
        )) {
          await drinkLogStore.upsertLog(remote);
        }
      }
    }
  }

  Future<void> _syncSleepRecords() async {
    final pending = await sleepStore.fetchPendingRecords();

    for (final local in pending) {
      if (local.isDeleted) {
        await _pushDelete('/sleep-records/${local.id}');
        await sleepStore.upsertRecord(local.copyWith(syncStatus: 'synced'));
        continue;
      }

      final payload = {
        'id': local.id,
        'sleep_start_at': local.sleepStartAt.toUtc().toIso8601String(),
        'sleep_end_at': local.sleepEndAt.toUtc().toIso8601String(),
        'quality_rating': local.qualityRating,
        'note': local.note,
      };

      final remoteJson = await _pushUpsert(
        collectionPath: '/sleep-records',
        itemPath: '/sleep-records/${local.id}',
        payload: payload,
      );
      if (remoteJson != null) {
        await sleepStore.upsertRecord(_sleepRecordFromRemote(remoteJson));
      }
    }

    final response = await dio.get<Map<String, dynamic>>(
      '/sleep-records',
      queryParameters: const {'include_deleted': 1, 'per_page': 100},
    );
    final items = response.data?['data'];
    if (items is List) {
      for (final raw in items) {
        if (raw is! Map<String, dynamic>) continue;
        final remote = _sleepRecordFromRemote(raw);
        final local = await sleepStore.findById(remote.id);
        if (_shouldAcceptRemote(
          localSyncStatus: local?.syncStatus,
          localUpdatedAt: local?.updatedAt,
          remoteUpdatedAt: remote.updatedAt,
        )) {
          await sleepStore.upsertRecord(remote);
        }
      }
    }
  }

  Future<void> _syncHeartRateRecords() async {
    final pending = await heartRateStore.fetchPendingRecords();

    for (final local in pending) {
      if (local.isDeleted) {
        await _pushDelete('/heart-rate-records/${local.id}');
        await heartRateStore.upsertRecord(local.copyWith(syncStatus: 'synced'));
        continue;
      }

      final payload = {
        'id': local.id,
        'bpm': local.bpm,
        'context': local.context,
        'measured_at': local.measuredAt.toUtc().toIso8601String(),
        'note': local.note,
      };

      final remoteJson = await _pushUpsert(
        collectionPath: '/heart-rate-records',
        itemPath: '/heart-rate-records/${local.id}',
        payload: payload,
      );
      if (remoteJson != null) {
        await heartRateStore.upsertRecord(
          _heartRateRecordFromRemote(remoteJson),
        );
      }
    }

    final response = await dio.get<Map<String, dynamic>>(
      '/heart-rate-records',
      queryParameters: const {'include_deleted': 1, 'per_page': 100},
    );
    final items = response.data?['data'];
    if (items is List) {
      for (final raw in items) {
        if (raw is! Map<String, dynamic>) continue;
        final remote = _heartRateRecordFromRemote(raw);
        final local = await heartRateStore.findById(remote.id);
        if (_shouldAcceptRemote(
          localSyncStatus: local?.syncStatus,
          localUpdatedAt: local?.updatedAt,
          remoteUpdatedAt: remote.updatedAt,
        )) {
          await heartRateStore.upsertRecord(remote);
        }
      }
    }
  }

  Future<Map<String, dynamic>?> _pushUpsert({
    required String collectionPath,
    required String itemPath,
    required Map<String, Object?> payload,
  }) async {
    try {
      final response = await dio.post<Map<String, dynamic>>(
        collectionPath,
        data: payload,
      );
      final data = response.data?['data'];
      return data is Map<String, dynamic> ? data : null;
    } on DioException catch (error) {
      if (error.response?.statusCode == 422) {
        final updatePayload = Map<String, Object?>.from(payload)..remove('id');
        final putResponse = await dio.put<Map<String, dynamic>>(
          itemPath,
          data: updatePayload,
        );
        final data = putResponse.data?['data'];
        return data is Map<String, dynamic> ? data : null;
      }
      rethrow;
    }
  }

  Future<void> _pushDelete(String itemPath) async {
    try {
      await dio.delete<void>(itemPath);
    } on DioException catch (error) {
      if (error.response?.statusCode == 404) {
        return;
      }
      rethrow;
    }
  }

  /// Last-Write-Wins (LWW) conflict rule:
  /// Accept remote record if missing locally, already synced locally, or
  /// remote `updated_at` is newer than or equal to local `updated_at`.
  bool _shouldAcceptRemote({
    required String? localSyncStatus,
    required DateTime? localUpdatedAt,
    required DateTime remoteUpdatedAt,
  }) {
    if (localSyncStatus == null || localUpdatedAt == null) {
      return true;
    }
    if (localSyncStatus != 'pending') {
      return true;
    }
    return !remoteUpdatedAt.isBefore(localUpdatedAt);
  }

  DrinkLog _drinkLogFromRemote(Map<String, dynamic> json) {
    final nowUtc = DateTime.now().toUtc();
    return DrinkLog(
      id: json['id'] as String,
      drinkName: json['drink_name'] as String,
      category: (json['category'] as String?) ?? 'other',
      volumeMl: (json['volume_ml'] as num).toInt(),
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      unitLabel: (json['unit_label'] as String?) ?? 'serving',
      abvPercent: (json['abv_percent'] as num).toDouble(),
      pureAlcoholGrams: (json['pure_alcohol_g'] as num).toDouble(),
      costAmount: (json['cost_amount'] as num?)?.toDouble(),
      consumedAt: DateTime.parse(json['consumed_at'] as String).toUtc(),
      note: json['note'] as String?,
      syncStatus: 'synced',
      isDeleted: json['deleted_at'] != null,
      createdAt: json['created_at'] is String
          ? DateTime.parse(json['created_at'] as String).toUtc()
          : nowUtc,
      updatedAt: json['updated_at'] is String
          ? DateTime.parse(json['updated_at'] as String).toUtc()
          : nowUtc,
    );
  }

  SleepRecord _sleepRecordFromRemote(Map<String, dynamic> json) {
    final nowUtc = DateTime.now().toUtc();
    return SleepRecord(
      id: json['id'] as String,
      sleepStartAt: DateTime.parse(json['sleep_start_at'] as String).toUtc(),
      sleepEndAt: DateTime.parse(json['sleep_end_at'] as String).toUtc(),
      durationMinutes: (json['duration_minutes'] as num).toInt(),
      qualityRating: (json['quality_rating'] as num?)?.toInt(),
      note: json['note'] as String?,
      syncStatus: 'synced',
      isDeleted: json['deleted_at'] != null,
      createdAt: json['created_at'] is String
          ? DateTime.parse(json['created_at'] as String).toUtc()
          : nowUtc,
      updatedAt: json['updated_at'] is String
          ? DateTime.parse(json['updated_at'] as String).toUtc()
          : nowUtc,
    );
  }

  HeartRateRecord _heartRateRecordFromRemote(Map<String, dynamic> json) {
    final nowUtc = DateTime.now().toUtc();
    return HeartRateRecord(
      id: json['id'] as String,
      bpm: (json['bpm'] as num).toInt(),
      context: (json['context'] as String?) ?? 'resting',
      measuredAt: DateTime.parse(json['measured_at'] as String).toUtc(),
      note: json['note'] as String?,
      syncStatus: 'synced',
      isDeleted: json['deleted_at'] != null,
      createdAt: json['created_at'] is String
          ? DateTime.parse(json['created_at'] as String).toUtc()
          : nowUtc,
      updatedAt: json['updated_at'] is String
          ? DateTime.parse(json['updated_at'] as String).toUtc()
          : nowUtc,
    );
  }

  Future<void> _syncGoal() async {
    final store = goalStore!;
    final local = await store.fetchGoal();

    if (local != null && local.syncStatus == 'pending') {
      final response = await dio.put<Map<String, dynamic>>(
        '/goals',
        data: {
          'daily_max_standard_drinks': local.dailyMaxStandardDrinks,
          'weekly_max_standard_drinks': local.weeklyMaxStandardDrinks,
          'weekly_alcohol_free_days_target': local.weeklyAlcoholFreeDaysTarget,
          'is_paused': local.isPaused,
          'currency_code': local.currencyCode,
          'avg_spend_per_drinking_day': local.avgSpendPerDrinkingDay,
          'monthly_savings_goal': local.monthlySavingsGoal,
        },
      );
      final data = response.data?['data'];
      if (data is Map<String, dynamic>) {
        await store.upsertGoal(_userGoalFromRemote(data));
      }
      return;
    }

    final response = await dio.get<Map<String, dynamic>>('/goals');
    final data = response.data?['data'];
    if (data is Map<String, dynamic>) {
      final remote = _userGoalFromRemote(data);
      if (_shouldAcceptRemote(
        localSyncStatus: local?.syncStatus,
        localUpdatedAt: local?.updatedAt,
        remoteUpdatedAt: remote.updatedAt,
      )) {
        await store.upsertGoal(remote);
      }
    }
  }

  Future<void> _syncDailyCheckIns() async {
    final store = checkInStore!;
    final pending = await store.fetchPendingCheckIns();

    for (final local in pending) {
      if (local.isDeleted) {
        await _pushDelete('/daily-check-ins/${local.id}');
        await store.upsertCheckIn(local.copyWith(syncStatus: 'synced'));
        continue;
      }

      final payload = {
        'id': local.id,
        'check_in_date': local.checkInDate,
        'mood': local.mood,
        'stress_level': local.stressLevel,
        'energy_level': local.energyLevel,
        'anxiety_level': local.anxietyLevel,
        'is_alcohol_free_day': local.isAlcoholFreeDay,
        'note': local.note,
      };

      final remoteJson = await _pushUpsert(
        collectionPath: '/daily-check-ins',
        itemPath: '/daily-check-ins/${local.id}',
        payload: payload,
      );
      if (remoteJson != null) {
        await store.upsertCheckIn(_dailyCheckInFromRemote(remoteJson));
      }
    }

    final response = await dio.get<Map<String, dynamic>>(
      '/daily-check-ins',
      queryParameters: const {'include_deleted': 1, 'per_page': 100},
    );
    final items = response.data?['data'];
    if (items is List) {
      for (final raw in items) {
        if (raw is! Map<String, dynamic>) continue;
        final remote = _dailyCheckInFromRemote(raw);
        final local = await store.findById(remote.id);
        if (_shouldAcceptRemote(
          localSyncStatus: local?.syncStatus,
          localUpdatedAt: local?.updatedAt,
          remoteUpdatedAt: remote.updatedAt,
        )) {
          await store.upsertCheckIn(remote);
        }
      }
    }
  }

  UserGoal _userGoalFromRemote(Map<String, dynamic> json) {
    final nowUtc = DateTime.now().toUtc();
    return UserGoal(
      dailyMaxStandardDrinks:
          (json['daily_max_standard_drinks'] as num?)?.toDouble(),
      weeklyMaxStandardDrinks:
          (json['weekly_max_standard_drinks'] as num?)?.toDouble(),
      weeklyAlcoholFreeDaysTarget:
          (json['weekly_alcohol_free_days_target'] as num?)?.toInt() ?? 2,
      isPaused: (json['is_paused'] as bool?) ?? false,
      pausedAt: json['paused_at'] is String
          ? DateTime.parse(json['paused_at'] as String).toUtc()
          : null,
      currencyCode: (json['currency_code'] as String?) ?? 'JPY',
      avgSpendPerDrinkingDay:
          (json['avg_spend_per_drinking_day'] as num?)?.toDouble(),
      monthlySavingsGoal: (json['monthly_savings_goal'] as num?)?.toDouble(),
      syncStatus: 'synced',
      updatedAt: json['updated_at'] is String
          ? DateTime.parse(json['updated_at'] as String).toUtc()
          : nowUtc,
    );
  }

  DailyCheckIn _dailyCheckInFromRemote(Map<String, dynamic> json) {
    final nowUtc = DateTime.now().toUtc();
    return DailyCheckIn(
      id: json['id'] as String,
      checkInDate: json['check_in_date'] as String,
      mood: (json['mood'] as num).toInt(),
      stressLevel: (json['stress_level'] as num).toInt(),
      energyLevel: (json['energy_level'] as num).toInt(),
      anxietyLevel: (json['anxiety_level'] as num).toInt(),
      isAlcoholFreeDay: (json['is_alcohol_free_day'] as bool?) ?? false,
      note: json['note'] as String?,
      syncStatus: 'synced',
      isDeleted: json['deleted_at'] != null,
      createdAt: json['created_at'] is String
          ? DateTime.parse(json['created_at'] as String).toUtc()
          : nowUtc,
      updatedAt: json['updated_at'] is String
          ? DateTime.parse(json['updated_at'] as String).toUtc()
          : nowUtc,
    );
  }
}

final syncServiceProvider = Provider<SyncService>((ref) {
  return SyncService(
    dio: ref.watch(dioProvider),
    drinkLogStore: ref.watch(drinkLogLocalStoreProvider),
    sleepStore: ref.watch(sleepLocalStoreProvider),
    heartRateStore: ref.watch(heartRateLocalStoreProvider),
    goalStore: ref.watch(goalLocalStoreProvider),
    checkInStore: ref.watch(checkInLocalStoreProvider),
  );
});
