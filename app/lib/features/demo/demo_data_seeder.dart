import 'package:alcohol_health_app/core/database/app_database.dart';
import 'package:alcohol_health_app/core/utils/alcohol_calculator.dart';
import 'package:alcohol_health_app/features/drink_log/data/drink_log_local_store.dart';
import 'package:alcohol_health_app/features/drink_log/domain/drink_log.dart';
import 'package:alcohol_health_app/features/drink_log/presentation/drink_log_controller.dart';
import 'package:alcohol_health_app/features/heart_rate/data/heart_rate_local_store.dart';
import 'package:alcohol_health_app/features/heart_rate/domain/heart_rate_record.dart';
import 'package:alcohol_health_app/features/heart_rate/presentation/heart_rate_controller.dart';
import 'package:alcohol_health_app/features/sleep/data/sleep_local_store.dart';
import 'package:alcohol_health_app/features/sleep/domain/sleep_record.dart';
import 'package:alcohol_health_app/features/sleep/presentation/sleep_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Idempotent 7-day demo data seeder using deterministic UUIDs so repeated taps
/// cleanly overwrite demo entries without ever duplicating totals.
class DemoDataSeeder {
  DemoDataSeeder(this._ref);

  final Ref _ref;

  Future<void> loadSevenDayDemoData() async {
    final drinkStore = _ref.read(drinkLogLocalStoreProvider);
    final sleepStore = _ref.read(sleepLocalStoreProvider);
    final hrStore = _ref.read(heartRateLocalStoreProvider);

    final nowUtc = DateTime.now().toUtc();
    final now = nowUtc.toLocal();

    final demoDrinks = [
      (
        id: '00000000-0000-4000-8000-000000000101',
        name: 'Craft Lager',
        cat: 'beer',
        ml: 350,
        qty: 2,
        unit: 'bottle',
        abv: 5.0,
        consumedLocal: DateTime(now.year, now.month, now.day, 12, 0),
        note: 'Lunch gathering',
      ),
      (
        id: '00000000-0000-4000-8000-000000000102',
        name: 'Pinot Noir',
        cat: 'wine',
        ml: 150,
        qty: 1,
        unit: 'glass',
        abv: 12.5,
        consumedLocal: DateTime(now.year, now.month, now.day, 20, 30)
            .subtract(const Duration(days: 1)),
        note: 'Dinner',
      ),
      (
        id: '00000000-0000-4000-8000-000000000103',
        name: 'Highball',
        cat: 'cocktail',
        ml: 350,
        qty: 2,
        unit: 'glass',
        abv: 7.0,
        consumedLocal: DateTime(now.year, now.month, now.day, 21, 0)
            .subtract(const Duration(days: 3)),
        note: null,
      ),
      (
        id: '00000000-0000-4000-8000-000000000104',
        name: 'Junmai Sake',
        cat: 'sake',
        ml: 180,
        qty: 1,
        unit: 'cup',
        abv: 15.0,
        consumedLocal: DateTime(now.year, now.month, now.day, 19, 30)
            .subtract(const Duration(days: 5)),
        note: null,
      ),
    ];

    for (final d in demoDrinks) {
      await drinkStore.upsertLog(
        DrinkLog(
          id: d.id,
          drinkName: d.name,
          category: d.cat,
          volumeMl: d.ml,
          quantity: d.qty,
          unitLabel: d.unit,
          abvPercent: d.abv,
          pureAlcoholGrams: AlcoholCalculator.calculatePureAlcoholGrams(
            volumeMl: d.ml,
            abvPercent: d.abv,
            quantity: d.qty,
          ),
          consumedAt: d.consumedLocal.toUtc(),
          note: d.note,
          syncStatus: 'pending',
          isDeleted: false,
          createdAt: nowUtc,
          updatedAt: nowUtc,
        ),
      );
    }

    // 5 mornings of sleep (mix of drinking nights & alcohol-free nights)
    final demoSleeps = [
      (id: '00000000-0000-4000-8000-000000000201', daysAgo: 0, mins: 405, q: 4),
      (id: '00000000-0000-4000-8000-000000000202', daysAgo: 1, mins: 465, q: 5),
      (id: '00000000-0000-4000-8000-000000000203', daysAgo: 2, mins: 395, q: 3),
      (id: '00000000-0000-4000-8000-000000000204', daysAgo: 3, mins: 470, q: 5),
      (id: '00000000-0000-4000-8000-000000000205', daysAgo: 4, mins: 410, q: 4),
    ];

    for (final s in demoSleeps) {
      final wakeUtc = DateTime(now.year, now.month, now.day, 7, 15)
          .subtract(Duration(days: s.daysAgo))
          .toUtc();
      await sleepStore.upsertRecord(
        SleepRecord(
          id: s.id,
          sleepStartAt: wakeUtc.subtract(Duration(minutes: s.mins)),
          sleepEndAt: wakeUtc,
          durationMinutes: s.mins,
          qualityRating: s.q,
          note: s.daysAgo == 0 ? 'Morning check-in' : null,
          syncStatus: 'pending',
          isDeleted: false,
          createdAt: nowUtc,
          updatedAt: nowUtc,
        ),
      );
    }

    // Resting/waking baseline + post-drink heart rate samples
    final demoHrs = [
      (id: '00000000-0000-4000-8000-000000000301', bpm: 61, ctx: 'resting', daysAgo: 0),
      (id: '00000000-0000-4000-8000-000000000302', bpm: 63, ctx: 'waking', daysAgo: 1),
      (id: '00000000-0000-4000-8000-000000000303', bpm: 72, ctx: 'post_drink', daysAgo: 3),
      (id: '00000000-0000-4000-8000-000000000304', bpm: 59, ctx: 'resting', daysAgo: 5),
    ];

    for (final h in demoHrs) {
      final measuredUtc = DateTime(now.year, now.month, now.day, 8, 30)
          .subtract(Duration(days: h.daysAgo))
          .toUtc();
      await hrStore.upsertRecord(
        HeartRateRecord(
          id: h.id,
          bpm: h.bpm,
          context: h.ctx,
          measuredAt: measuredUtc,
          syncStatus: 'pending',
          isDeleted: false,
          createdAt: nowUtc,
          updatedAt: nowUtc,
        ),
      );
    }

    await _refreshAll();
  }

  Future<void> clearDemoData() async {
    await _ref.read(localDataClearerProvider).clearAllHealthData();
    await _refreshAll();
  }

  Future<void> _refreshAll() async {
    await _ref.read(drinkLogControllerProvider.notifier).refresh();
    await _ref.read(sleepControllerProvider.notifier).refresh();
    await _ref.read(heartRateControllerProvider.notifier).refresh();
  }
}

final demoDataSeederProvider = Provider<DemoDataSeeder>((ref) {
  return DemoDataSeeder(ref);
});
