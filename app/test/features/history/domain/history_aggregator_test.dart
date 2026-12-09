import 'package:alcohol_health_app/features/drink_log/domain/drink_log.dart';
import 'package:alcohol_health_app/features/heart_rate/domain/heart_rate_record.dart';
import 'package:alcohol_health_app/features/history/domain/history_aggregator.dart';
import 'package:alcohol_health_app/features/history/domain/history_models.dart';
import 'package:alcohol_health_app/features/sleep/domain/sleep_record.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final fixedNow = DateTime(2026, 12, 9, 18, 0);

  DrinkLog makeDrink({
    required String id,
    required DateTime consumedLocal,
    required double grams,
  }) {
    final utc = consumedLocal.toUtc();
    return DrinkLog(
      id: id,
      drinkName: 'Beer $id',
      category: 'beer',
      volumeMl: 350,
      abvPercent: 5.0,
      pureAlcoholGrams: grams,
      consumedAt: utc,
      syncStatus: 'synced',
      isDeleted: false,
      createdAt: utc,
      updatedAt: utc,
    );
  }

  SleepRecord makeSleep({
    required String id,
    required DateTime endLocal,
    required int durationMinutes,
  }) {
    final endUtc = endLocal.toUtc();
    return SleepRecord(
      id: id,
      sleepStartAt: endUtc.subtract(Duration(minutes: durationMinutes)),
      sleepEndAt: endUtc,
      durationMinutes: durationMinutes,
      qualityRating: 4,
      syncStatus: 'synced',
      isDeleted: false,
      createdAt: endUtc,
      updatedAt: endUtc,
    );
  }

  HeartRateRecord makeHeartRate({
    required String id,
    required DateTime measuredLocal,
    required int bpm,
  }) {
    final utc = measuredLocal.toUtc();
    return HeartRateRecord(
      id: id,
      bpm: bpm,
      context: 'resting',
      measuredAt: utc,
      syncStatus: 'synced',
      isDeleted: false,
      createdAt: utc,
      updatedAt: utc,
    );
  }

  group('HistoryAggregator', () {
    test('computes 7D vs 30D objective totals, averages, and alcohol-free days', () {
      final drinks = [
        makeDrink(
          id: 'today',
          consumedLocal: DateTime(2026, 12, 9, 12, 0),
          grams: 13.81,
        ),
        makeDrink(
          id: 'two-days-ago',
          consumedLocal: DateTime(2026, 12, 7, 20, 0),
          grams: 10.0,
        ),
        // Outside 7D window, inside 30D window (15 days ago)
        makeDrink(
          id: 'fifteen-days-ago',
          consumedLocal: DateTime(2026, 11, 24, 19, 0),
          grams: 20.0,
        ),
        // Outside 30D window (40 days ago)
        makeDrink(
          id: 'forty-days-ago',
          consumedLocal: DateTime(2026, 10, 30, 19, 0),
          grams: 50.0,
        ),
      ];

      final sleeps = [
        makeSleep(
          id: 's1',
          endLocal: DateTime(2026, 12, 9, 7, 0),
          durationMinutes: 450,
        ),
        makeSleep(
          id: 's2',
          endLocal: DateTime(2026, 12, 8, 7, 0),
          durationMinutes: 390,
        ),
      ];

      final heartRates = [
        makeHeartRate(
          id: 'h1',
          measuredLocal: DateTime(2026, 12, 9, 8, 0),
          bpm: 60,
        ),
        makeHeartRate(
          id: 'h2',
          measuredLocal: DateTime(2026, 12, 7, 8, 0),
          bpm: 66,
        ),
      ];

      final summary7d = HistoryAggregator.buildSummary(
        range: HistoryRange.sevenDays,
        drinkLogs: drinks,
        sleepRecords: sleeps,
        heartRateRecords: heartRates,
        standardDrinkUnitGrams: 10.0,
        now: fixedNow,
      );

      expect(summary7d.dailyAlcoholPoints.length, 7);
      expect(summary7d.totalPureAlcoholGrams, 23.81);
      expect(summary7d.totalStandardDrinks, 2.38);
      expect(summary7d.alcoholFreeDays, 5);
      expect(summary7d.averageSleepMinutes, 420);
      expect(summary7d.formattedAverageSleep, '7h 00m');
      expect(summary7d.averageHeartRateBpm, 63);

      final summary30d = HistoryAggregator.buildSummary(
        range: HistoryRange.thirtyDays,
        drinkLogs: drinks,
        sleepRecords: sleeps,
        heartRateRecords: heartRates,
        standardDrinkUnitGrams: 10.0,
        now: fixedNow,
      );

      expect(summary30d.dailyAlcoholPoints.length, 30);
      expect(summary30d.totalPureAlcoholGrams, 43.81);
      expect(summary30d.alcoholFreeDays, 27);
    });

    test('groups timeline by local date descending and filters by category', () {
      final drinks = [
        makeDrink(
          id: 'd1',
          consumedLocal: DateTime(2026, 12, 9, 17, 0),
          grams: 13.81,
        ),
      ];
      final sleeps = [
        makeSleep(
          id: 's1',
          endLocal: DateTime(2026, 12, 8, 7, 0),
          durationMinutes: 420,
        ),
      ];
      final heartRates = [
        makeHeartRate(
          id: 'h1',
          measuredLocal: DateTime(2026, 12, 9, 9, 0),
          bpm: 62,
        ),
      ];

      final allGroups = HistoryAggregator.buildTimeline(
        range: HistoryRange.sevenDays,
        filter: HistoryCategoryFilter.all,
        drinkLogs: drinks,
        sleepRecords: sleeps,
        heartRateRecords: heartRates,
        now: fixedNow,
      );

      expect(allGroups.length, 2);
      expect(allGroups[0].headerLabel, 'Today · Dec 9');
      expect(allGroups[0].entries.length, 2);
      expect(allGroups[0].entries[0].type, HistoryEntryType.drink);
      expect(allGroups[0].entries[1].type, HistoryEntryType.heartRate);
      expect(allGroups[1].headerLabel, 'Yesterday · Dec 8');
      expect(allGroups[1].entries.single.type, HistoryEntryType.sleep);

      final sleepOnly = HistoryAggregator.buildTimeline(
        range: HistoryRange.sevenDays,
        filter: HistoryCategoryFilter.sleep,
        drinkLogs: drinks,
        sleepRecords: sleeps,
        heartRateRecords: heartRates,
        now: fixedNow,
      );

      expect(sleepOnly.length, 1);
      expect(sleepOnly.single.entries.single.id, 'sleep_s1');
    });
  });
}
