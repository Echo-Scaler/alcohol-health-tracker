import 'package:alcohol_health_app/core/utils/alcohol_calculator.dart';
import 'package:alcohol_health_app/features/drink_log/data/drink_log_local_store.dart';
import 'package:alcohol_health_app/features/drink_log/domain/drink_log.dart';
import 'package:alcohol_health_app/features/home/domain/home_dashboard_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

class DrinkLogRepository {
  DrinkLogRepository({
    required this.localStore,
    Uuid? uuid,
  }) : _uuid = uuid ?? const Uuid();

  final DrinkLogLocalStore localStore;
  final Uuid _uuid;

  Future<List<DrinkLog>> listActiveLogs() {
    return localStore.fetchActiveLogs();
  }

  Future<DrinkLog> addLog({
    required String drinkName,
    required String category,
    required int volumeMl,
    required double abvPercent,
    int quantity = 1,
    String unitLabel = 'serving',
    double? costAmount,
    DateTime? consumedAt,
    String? note,
  }) async {
    final nowUtc = DateTime.now().toUtc();
    final trimmedNote = note?.trim();
    final pureAlcohol = AlcoholCalculator.calculatePureAlcoholGrams(
      volumeMl: volumeMl,
      abvPercent: abvPercent,
      quantity: quantity,
    );

    final log = DrinkLog(
      id: _uuid.v4(),
      drinkName: drinkName.trim(),
      category: category,
      volumeMl: volumeMl,
      quantity: quantity,
      unitLabel: unitLabel,
      abvPercent: abvPercent,
      pureAlcoholGrams: pureAlcohol,
      costAmount: costAmount,
      consumedAt: (consumedAt ?? nowUtc).toUtc(),
      note: (trimmedNote == null || trimmedNote.isEmpty) ? null : trimmedNote,
      syncStatus: 'pending',
      isDeleted: false,
      createdAt: nowUtc,
      updatedAt: nowUtc,
    );

    await localStore.upsertLog(log);
    return log;
  }

  Future<DrinkLog> updateLog({
    required DrinkLog existing,
    required String drinkName,
    required String category,
    required int volumeMl,
    required double abvPercent,
    int? quantity,
    String? unitLabel,
    double? costAmount,
    bool clearCostAmount = false,
    DateTime? consumedAt,
    String? note,
  }) async {
    final nowUtc = DateTime.now().toUtc();
    final trimmedNote = note?.trim();
    final effectiveQty = quantity ?? existing.quantity;
    final effectiveUnit = unitLabel ?? existing.unitLabel;
    final pureAlcohol = AlcoholCalculator.calculatePureAlcoholGrams(
      volumeMl: volumeMl,
      abvPercent: abvPercent,
      quantity: effectiveQty,
    );

    final updated = existing.copyWith(
      drinkName: drinkName.trim(),
      category: category,
      volumeMl: volumeMl,
      quantity: effectiveQty,
      unitLabel: effectiveUnit,
      abvPercent: abvPercent,
      pureAlcoholGrams: pureAlcohol,
      costAmount: costAmount,
      clearCostAmount: clearCostAmount,
      consumedAt: (consumedAt ?? existing.consumedAt).toUtc(),
      note: (trimmedNote == null || trimmedNote.isEmpty) ? null : trimmedNote,
      clearNote: trimmedNote == null || trimmedNote.isEmpty,
      syncStatus: 'pending',
      updatedAt: nowUtc,
    );

    await localStore.upsertLog(updated);
    return updated;
  }

  Future<void> softDeleteLog(String id) {
    return localStore.markDeleted(
      id: id,
      updatedAtUtc: DateTime.now().toUtc(),
    );
  }

  /// Filters logs belonging to the user's current local calendar day.
  static List<DrinkLog> todayLogs(List<DrinkLog> logs, {DateTime? now}) {
    final localNow = (now ?? DateTime.now()).toLocal();
    return logs.where((log) {
      final localTime = log.consumedAt.toLocal();
      return localTime.year == localNow.year &&
          localTime.month == localNow.month &&
          localTime.day == localNow.day;
    }).toList();
  }

  static double totalPureAlcoholGrams(List<DrinkLog> logs) {
    final sum = logs.fold<double>(
      0.0,
      (acc, log) => acc + log.pureAlcoholGrams,
    );
    return (sum * 100).roundToDouble() / 100;
  }

  /// Builds 7-day objective pure alcohol totals grouped by local calendar day.
  static List<DailyAlcoholPoint> lastSevenDaysTrend(
    List<DrinkLog> logs, {
    DateTime? now,
  }) {
    const weekdayLabels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final localNow = (now ?? DateTime.now()).toLocal();
    final todayStart = DateTime(localNow.year, localNow.month, localNow.day);

    return List.generate(7, (index) {
      final day = todayStart.subtract(Duration(days: 6 - index));
      final dayLogs = logs.where((log) {
        final localTime = log.consumedAt.toLocal();
        return localTime.year == day.year &&
            localTime.month == day.month &&
            localTime.day == day.day;
      });
      final total = dayLogs.fold<double>(
        0.0,
        (acc, log) => acc + log.pureAlcoholGrams,
      );

      return DailyAlcoholPoint(
        dayLabel: weekdayLabels[day.weekday - 1],
        pureAlcoholGrams: (total * 100).roundToDouble() / 100,
        isToday: index == 6,
      );
    });
  }
}

final drinkLogRepositoryProvider = Provider<DrinkLogRepository>((ref) {
  return DrinkLogRepository(
    localStore: ref.watch(drinkLogLocalStoreProvider),
  );
});
