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
        'produces dynamic Today & 7-Day insights, 18h overnight sleep attribution, and HR baseline split',
        () {
      final drinks = [
        makeDrink(
          id: 'd-dec7-late',
          consumedLocal: DateTime(2026, 12, 7, 21, 30),
          grams: 20.0,
        ),
        makeDrink(
          id: 'd-today',
          consumedLocal: DateTime(2026, 12, 9, 12, 0),
          grams: 20.0,
        ),
      ];

      final sleeps = [
        makeSleep(
          id: 's-drink-night',
          startLocal: DateTime(2026, 12, 7, 23, 30),
          durationMinutes: 390,
        ),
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

      expect(insights.daily.pureAlcoholGrams, 20.0);
      expect(insights.daily.standardDrinks, 2.0);
      expect(insights.daily.hydrationReminderMl, 500);
      expect(insights.daily.isHydrationCapped, isFalse);
      expect(insights.daily.sleepMinutes, 450);
      expect(insights.daily.latestHeartRateBpm, 60);
      expect(insights.daily.explanation, contains('20.0 g'));

      expect(insights.weekly.totalPureAlcoholGrams, 40.0);
      expect(insights.weekly.alcoholFreeDays, 5);
      expect(insights.weekly.sleepDeltaMinutes, -60);
      expect(insights.weekly.lateNightDrinkCount, 1);
      expect(insights.weekly.heartRateDeltaBpm, 12);
      expect(insights.weekly.explanation, contains('5/7 alcohol-free days'));
    });

    test('caps hydration reminder safely at 1500 ml even with high drink logs',
        () {
      final drinks = [
        makeDrink(
          id: 'd-heavy',
          consumedLocal: DateTime(2026, 12, 9, 12, 0),
          grams: 222.12, // 22.21 standard drinks -> raw would be 5553 ml!
        ),
      ];

      final insights = HealthInsightsAnalyzer.analyze(
        drinkLogs: drinks,
        sleepRecords: const [],
        heartRateRecords: const [],
        standardDrinkUnitGrams: 10.0,
        now: fixedNow,
      );

      expect(insights.daily.hydrationReminderMl, 1500);
      expect(insights.daily.isHydrationCapped, isTrue);
      expect(insights.daily.explanation, contains('1500 ml'));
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

      expect(insights.alcoholFreeStreakDays, 3);
      expect(insights.daily.hydrationReminderMl, 0);
      expect(insights.daily.explanation, contains('No alcohol logged today'));
    });
  });
}
