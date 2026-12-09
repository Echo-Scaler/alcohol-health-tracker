import 'package:alcohol_health_app/features/drink_log/domain/drink_log.dart';
import 'package:alcohol_health_app/features/heart_rate/domain/heart_rate_record.dart';
import 'package:alcohol_health_app/features/insights/domain/health_insights_analyzer.dart';
import 'package:alcohol_health_app/features/sleep/domain/sleep_record.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final fixedNow = DateTime(2026, 12, 9, 14, 0);

  DrinkLog makeDrink({
    required String id,
    required DateTime consumedLocal,
    required double grams,
  }) {
    final utc = consumedLocal.toUtc();
    return DrinkLog(
      id: id,
      drinkName: 'Drink $id',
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
    required DateTime startLocal,
    required int durationMinutes,
  }) {
    final startUtc = startLocal.toUtc();
    final endUtc = startUtc.add(Duration(minutes: durationMinutes));
    return SleepRecord(
      id: id,
      sleepStartAt: startUtc,
      sleepEndAt: endUtc,
      durationMinutes: durationMinutes,
      qualityRating: 4,
      syncStatus: 'synced',
      isDeleted: false,
      createdAt: endUtc,
      updatedAt: endUtc,
    );
  }

  HeartRateRecord makeHr({
    required String id,
    required DateTime measuredLocal,
    required int bpm,
    required String context,
  }) {
    final utc = measuredLocal.toUtc();
    return HeartRateRecord(
      id: id,
      bpm: bpm,
      context: context,
      measuredAt: utc,
      syncStatus: 'synced',
      isDeleted: false,
      createdAt: utc,
      updatedAt: utc,
    );
  }

  group('HealthInsightsAnalyzer', () {
    test(
        'attributes evening drinks to overnight sleep via 18h window, detects 3h pre-bedtime drink, and separates HR baseline vs post-drink',
        () {
      // Dec 7 21:30 drink -> within 3h of Dec 7 23:30 bedtime (ends Dec 8 06:00, 390 min)
      final drinks = [
        makeDrink(
          id: 'd-dec7-late',
          consumedLocal: DateTime(2026, 12, 7, 21, 30),
          grams: 20.0,
        ),
        // Today Dec 9 12:00 drink -> 20g = 2.0 WHO drinks -> 500 ml hydration reference
        makeDrink(
          id: 'd-today',
          consumedLocal: DateTime(2026, 12, 9, 12, 0),
          grams: 20.0,
        ),
      ];

      final sleeps = [
        // Drinking night: Dec 7 23:30 -> Dec 8 06:00 (390 min)
        makeSleep(
          id: 's-drink-night',
          startLocal: DateTime(2026, 12, 7, 23, 30),
          durationMinutes: 390,
        ),
        // Alcohol-free night: Dec 8 23:00 -> Dec 9 06:30 (450 min)
        makeSleep(
          id: 's-free-night',
          startLocal: DateTime(2026, 12, 8, 23, 0),
          durationMinutes: 450,
        ),
      ];

      final heartRates = [
        makeHr(
          id: 'h-rest',
          measuredLocal: DateTime(2026, 12, 9, 7, 0),
          bpm: 60,
          context: 'resting',
        ),
        makeHr(
          id: 'h-wake',
          measuredLocal: DateTime(2026, 12, 8, 7, 0),
          bpm: 62,
          context: 'waking',
        ),
        makeHr(
          id: 'h-post',
          measuredLocal: DateTime(2026, 12, 7, 22, 0),
          bpm: 73,
          context: 'post_drink',
        ),
      ];

      final insights = HealthInsightsAnalyzer.analyze(
        drinkLogs: drinks,
        sleepRecords: sleeps,
        heartRateRecords: heartRates,
        standardDrinkUnitGrams: 10.0,
        now: fixedNow,
      );

      expect(insights.todayPureAlcoholGrams, 20.0);
      expect(insights.todayStandardDrinks, 2.0);
      expect(insights.todayHydrationMl, 500);
      expect(insights.alcoholFreeStreakDays, 0);

      expect(insights.drinkNightSleepCount, 1);
      expect(insights.alcoholFreeSleepCount, 1);
      expect(insights.avgSleepAfterDrinkMinutes, 390);
      expect(insights.avgSleepAlcoholFreeMinutes, 450);
      expect(insights.sleepDeltaMinutes, -60);
      expect(insights.lateNightDrinkCount, 1);

      expect(insights.avgRestingBaselineBpm, 61);
      expect(insights.avgPostDrinkBpm, 73);
      expect(insights.heartRateDeltaBpm, 12);
    });

    test('computes alcohol-free streak accurately when recent days have 0g', () {
      final drinks = [
        makeDrink(
          id: 'd-3days-ago',
          consumedLocal: DateTime(2026, 12, 6, 20, 0),
          grams: 13.81,
        ),
      ];

      final insights = HealthInsightsAnalyzer.analyze(
        drinkLogs: drinks,
        sleepRecords: const [],
        heartRateRecords: const [],
        standardDrinkUnitGrams: 10.0,
        now: fixedNow,
      );

      // Dec 9, Dec 8, Dec 7 are alcohol-free -> 3-day streak
      expect(insights.alcoholFreeStreakDays, 3);
      expect(insights.todayHydrationMl, 0);
      expect(insights.hasSleepComparison, isFalse);
      expect(insights.hasHeartRateComparison, isFalse);
    });
  });
}
