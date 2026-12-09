import 'package:alcohol_health_app/core/database/app_database.dart';
import 'package:alcohol_health_app/features/drink_log/data/drink_log_repository.dart';
import 'package:alcohol_health_app/features/drink_log/presentation/drink_log_controller.dart';
import 'package:alcohol_health_app/features/heart_rate/data/heart_rate_repository.dart';
import 'package:alcohol_health_app/features/heart_rate/presentation/heart_rate_controller.dart';
import 'package:alcohol_health_app/features/sleep/data/sleep_repository.dart';
import 'package:alcohol_health_app/features/sleep/presentation/sleep_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Populates 7 days of realistic objective Drink, Sleep, and Heart Rate sample
/// logs on demand so users can review charts, Bento tiles, and timeline UI
/// without polluting clean new accounts by default.
class DemoDataSeeder {
  DemoDataSeeder(this._ref);

  final Ref _ref;

  Future<void> loadSevenDayDemoData() async {
    final drinkRepo = _ref.read(drinkLogRepositoryProvider);
    final sleepRepo = _ref.read(sleepRepositoryProvider);
    final hrRepo = _ref.read(heartRateRepositoryProvider);

    final now = DateTime.now().toLocal();
    final todayNoon = DateTime(now.year, now.month, now.day, 12, 0);

    // 7-day objective drink samples with varied bottle/glass/can quantities & ABVs
    await drinkRepo.addLog(
      drinkName: 'Craft Lager',
      category: 'beer',
      volumeMl: 350,
      quantity: 2,
      unitLabel: 'bottle',
      abvPercent: 5.0,
      consumedAt: todayNoon.subtract(const Duration(hours: 2)).toUtc(),
      note: 'Lunch gathering',
    );
    await drinkRepo.addLog(
      drinkName: 'Pinot Noir',
      category: 'wine',
      volumeMl: 150,
      quantity: 1,
      unitLabel: 'glass',
      abvPercent: 12.5,
      consumedAt: todayNoon.subtract(const Duration(days: 1, hours: 1)).toUtc(),
      note: 'Dinner',
    );
    await drinkRepo.addLog(
      drinkName: 'Highball',
      category: 'cocktail',
      volumeMl: 350,
      quantity: 2,
      unitLabel: 'glass',
      abvPercent: 7.0,
      consumedAt: todayNoon.subtract(const Duration(days: 3, hours: 2)).toUtc(),
    );
    await drinkRepo.addLog(
      drinkName: 'Junmai Sake',
      category: 'sake',
      volumeMl: 180,
      quantity: 1,
      unitLabel: 'cup',
      abvPercent: 15.0,
      consumedAt: todayNoon.subtract(const Duration(days: 5, hours: 3)).toUtc(),
    );

    // Sleep samples across the last 5 mornings
    final sleepDurations = [455, 420, 480, 390, 440];
    final sleepQualities = [4, 4, 5, 3, 4];
    for (var i = 0; i < sleepDurations.length; i++) {
      final wakeTime = DateTime(now.year, now.month, now.day, 7, 15)
          .subtract(Duration(days: i));
      await sleepRepo.addRecord(
        durationMinutes: sleepDurations[i],
        sleepEndAt: wakeTime.toUtc(),
        qualityRating: sleepQualities[i],
        note: i == 0 ? 'Woke up rested' : null,
      );
    }

    // Heart rate samples across the last 4 days
    final bpmSamples = [
      (bpm: 61, ctx: 'resting', daysAgo: 0),
      (bpm: 64, ctx: 'waking', daysAgo: 1),
      (bpm: 72, ctx: 'post_drink', daysAgo: 3),
      (bpm: 59, ctx: 'resting', daysAgo: 5),
    ];
    for (final sample in bpmSamples) {
      final measured = DateTime(now.year, now.month, now.day, 8, 30)
          .subtract(Duration(days: sample.daysAgo));
      await hrRepo.addRecord(
        bpm: sample.bpm,
        context: sample.ctx,
        measuredAt: measured.toUtc(),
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
