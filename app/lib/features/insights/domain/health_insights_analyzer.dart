import 'dart:math' as math;

import 'package:alcohol_health_app/core/utils/alcohol_calculator.dart';
import 'package:alcohol_health_app/features/drink_log/domain/drink_log.dart';
import 'package:alcohol_health_app/features/heart_rate/domain/heart_rate_record.dart';
import 'package:alcohol_health_app/features/insights/domain/health_insights.dart';
import 'package:alcohol_health_app/features/sleep/domain/sleep_record.dart';

/// Pure-Dart analyzer producing dynamic Today (Daily) and 7-Day (Weekly)
/// objective insights with transparent, non-medical explanations.
abstract final class HealthInsightsAnalyzer {
  static const int hydrationMlPerStandardDrink = 250;
  static const int maxHydrationReminderMl = 1500;
  static const Duration _sleepAttributionLookback = Duration(hours: 18);
  static const Duration _lateDrinkThreshold = Duration(hours: 3);

  static HealthInsights analyze({
    required List<DrinkLog> drinkLogs,
    required List<SleepRecord> sleepRecords,
    required List<HeartRateRecord> heartRateRecords,
    required double standardDrinkUnitGrams,
    int windowDays = 7,
    DateTime? now,
  }) {
    final effectiveWindowDays = windowDays < 1 ? 7 : windowDays;
    final localNow = (now ?? DateTime.now()).toLocal();
    final todayStart = DateTime(localNow.year, localNow.month, localNow.day);
    final windowStart =
        todayStart.subtract(Duration(days: effectiveWindowDays - 1));
    final windowEndExclusive = todayStart.add(const Duration(days: 1));

    bool isInWindow(DateTime utcTime) {
      final local = utcTime.toLocal();
      return !local.isBefore(windowStart) && local.isBefore(windowEndExclusive);
    }

    bool isToday(DateTime utcTime) {
      final local = utcTime.toLocal();
      return local.year == todayStart.year &&
          local.month == todayStart.month &&
          local.day == todayStart.day;
    }

    // --- 1. Daily (Today) Snapshot ---
    final todayDrinks = drinkLogs.where((d) => isToday(d.consumedAt)).toList();
    final todayPureAlcohol = _roundTwoDecimals(
      todayDrinks.fold<double>(0.0, (acc, d) => acc + d.pureAlcoholGrams),
    );
    final todayStandardDrinks = AlcoholCalculator.calculateStandardDrinks(
      pureAlcoholGrams: todayPureAlcohol,
      standardDrinkGrams: standardDrinkUnitGrams,
    );

    final rawHydrationMl = todayStandardDrinks > 0
        ? (todayStandardDrinks * hydrationMlPerStandardDrink).round()
        : 0;
    final isHydrationCapped = rawHydrationMl > maxHydrationReminderMl;
    final safeHydrationMl = math.min(rawHydrationMl, maxHydrationReminderMl);

    final todaySleeps = sleepRecords.where((s) => isToday(s.sleepEndAt)).toList()
      ..sort((a, b) => b.sleepEndAt.compareTo(a.sleepEndAt));
    final todaySleepMinutes =
        todaySleeps.isNotEmpty ? todaySleeps.first.durationMinutes : null;

    final todayHrs = heartRateRecords
        .where((h) => isToday(h.measuredAt))
        .toList()
      ..sort((a, b) => b.measuredAt.compareTo(a.measuredAt));
    final latestTodayHr = todayHrs.isNotEmpty ? todayHrs.first : null;

    final dailyExplanation = _buildDailyExplanation(
      pureAlcoholGrams: todayPureAlcohol,
      standardDrinks: todayStandardDrinks,
      hydrationMl: safeHydrationMl,
      isHydrationCapped: isHydrationCapped,
      sleepMinutes: todaySleepMinutes,
      latestHr: latestTodayHr,
    );

    final daily = DailyInsightSnapshot(
      pureAlcoholGrams: todayPureAlcohol,
      standardDrinks: todayStandardDrinks,
      drinkCount: todayDrinks.length,
      hydrationReminderMl: safeHydrationMl,
      isHydrationCapped: isHydrationCapped,
      sleepMinutes: todaySleepMinutes,
      latestHeartRateBpm: latestTodayHr?.bpm,
      latestHeartRateContext: latestTodayHr?.context,
      explanation: dailyExplanation,
    );

    // --- 2. Alcohol-Free Streak (up to 30 days lookback) ---
    var streak = 0;
    for (var dayOffset = 0; dayOffset < 30; dayOffset++) {
      final day = todayStart.subtract(Duration(days: dayOffset));
      final hadAlcohol = drinkLogs.any((d) {
        final local = d.consumedAt.toLocal();
        return local.year == day.year &&
            local.month == day.month &&
            local.day == day.day &&
            d.pureAlcoholGrams > 0;
      });
      if (hadAlcohol) {
        break;
      }
      streak++;
    }

    // --- 3. Weekly / Window Snapshot ---
    final windowDrinks =
        drinkLogs.where((d) => isInWindow(d.consumedAt)).toList();
    final windowSleeps =
        sleepRecords.where((s) => isInWindow(s.sleepEndAt)).toList();
    final windowHeartRates =
        heartRateRecords.where((h) => isInWindow(h.measuredAt)).toList();

    final weeklyTotalAlcohol = _roundTwoDecimals(
      windowDrinks.fold<double>(0.0, (acc, d) => acc + d.pureAlcoholGrams),
    );
    final weeklyStandardDrinks = AlcoholCalculator.calculateStandardDrinks(
      pureAlcoholGrams: weeklyTotalAlcohol,
      standardDrinkGrams: standardDrinkUnitGrams,
    );

    var alcoholFreeDays = 0;
    for (var i = 0; i < effectiveWindowDays; i++) {
      final day = windowStart.add(Duration(days: i));
      final hadAlcohol = windowDrinks.any((d) {
        final local = d.consumedAt.toLocal();
        return local.year == day.year &&
            local.month == day.month &&
            local.day == day.day &&
            d.pureAlcoholGrams > 0;
      });
      if (!hadAlcohol) {
        alcoholFreeDays++;
      }
    }

    final drinkNightDurations = <int>[];
    final alcoholFreeDurations = <int>[];
    var lateNightDrinkCount = 0;

    for (final sleep in windowSleeps) {
      final sleepStartUtc = sleep.sleepStartAt.toUtc();
      final sleepEndUtc = sleep.sleepEndAt.toUtc();
      final attributionStart = sleepStartUtc.subtract(_sleepAttributionLookback);
      final lateWindowStart = sleepStartUtc.subtract(_lateDrinkThreshold);

      final linkedDrinks = drinkLogs.where((d) {
        if (d.pureAlcoholGrams <= 0) {
          return false;
        }
        final consumedUtc = d.consumedAt.toUtc();
        return !consumedUtc.isBefore(attributionStart) &&
            !consumedUtc.isAfter(sleepEndUtc);
      }).toList();

      if (linkedDrinks.isNotEmpty) {
        drinkNightDurations.add(sleep.durationMinutes);
        final hasLateDrink = linkedDrinks.any((d) {
          final consumedUtc = d.consumedAt.toUtc();
          return !consumedUtc.isBefore(lateWindowStart) &&
              !consumedUtc.isAfter(sleepStartUtc);
        });
        if (hasLateDrink) {
          lateNightDrinkCount++;
        }
      } else {
        alcoholFreeDurations.add(sleep.durationMinutes);
      }
    }

    final avgSleepMinutes = _averageInt(
      windowSleeps.map((s) => s.durationMinutes).toList(),
    );
    final avgSleepAfterDrink = _averageInt(drinkNightDurations);
    final avgSleepAlcoholFree = _averageInt(alcoholFreeDurations);

    final avgHeartRateBpm =
        _averageInt(windowHeartRates.map((h) => h.bpm).toList());
    final baselineBpms = windowHeartRates
        .where((h) => h.context == 'resting' || h.context == 'waking')
        .map((h) => h.bpm)
        .toList();
    final postDrinkBpms = windowHeartRates
        .where((h) => h.context == 'post_drink')
        .map((h) => h.bpm)
        .toList();
    final avgRestingBaselineBpm = _averageInt(baselineBpms);
    final avgPostDrinkBpm = _averageInt(postDrinkBpms);

    final weeklyExplanation = _buildWeeklyExplanation(
      windowDays: effectiveWindowDays,
      totalAlcohol: weeklyTotalAlcohol,
      totalStdDrinks: weeklyStandardDrinks,
      alcoholFreeDays: alcoholFreeDays,
      avgSleepAfterDrink: avgSleepAfterDrink,
      avgSleepAlcoholFree: avgSleepAlcoholFree,
      avgRestingBpm: avgRestingBaselineBpm,
      avgPostDrinkBpm: avgPostDrinkBpm,
    );

    final weekly = WeeklyInsightSnapshot(
      totalPureAlcoholGrams: weeklyTotalAlcohol,
      totalStandardDrinks: weeklyStandardDrinks,
      alcoholFreeDays: alcoholFreeDays,
      drinkLogCount: windowDrinks.length,
      avgSleepMinutes: avgSleepMinutes,
      avgSleepAfterDrinkMinutes: avgSleepAfterDrink,
      avgSleepAlcoholFreeMinutes: avgSleepAlcoholFree,
      drinkNightSleepCount: drinkNightDurations.length,
      alcoholFreeSleepCount: alcoholFreeDurations.length,
      lateNightDrinkCount: lateNightDrinkCount,
      avgHeartRateBpm: avgHeartRateBpm,
      avgRestingBaselineBpm: avgRestingBaselineBpm,
      avgPostDrinkBpm: avgPostDrinkBpm,
      explanation: weeklyExplanation,
    );

    return HealthInsights(
      daily: daily,
      weekly: weekly,
      alcoholFreeStreakDays: streak,
      standardDrinkUnitGrams: standardDrinkUnitGrams,
    );
  }

  static String _buildDailyExplanation({
    required double pureAlcoholGrams,
    required double standardDrinks,
    required int hydrationMl,
    required bool isHydrationCapped,
    required int? sleepMinutes,
    required HeartRateRecord? latestHr,
  }) {
    final parts = <String>[];
    if (pureAlcoholGrams <= 0) {
      parts.add('No alcohol logged today (0.0 g).');
    } else {
      final waterText = isHydrationCapped
          ? 'Sip water steadily (~250 ml between drinks, capped reminder at $hydrationMl ml).'
          : 'Pacing with ~$hydrationMl ml water (~250 ml per drink) and finishing 3h+ before bed supports overnight recovery.';
      parts.add(
        'Today: ${pureAlcoholGrams.toStringAsFixed(1)} g (${standardDrinks.toStringAsFixed(1)} WHO drinks). $waterText',
      );
    }

    if (sleepMinutes != null) {
      parts.add(
        'Logged sleep today: ${HealthInsights.formatMinutes(sleepMinutes)}.',
      );
    }
    if (latestHr != null) {
      parts.add(
        'Latest heart rate: ${latestHr.bpm} bpm (${HeartRateContexts.label(latestHr.context).toLowerCase()}).',
      );
    }

    return parts.join(' ');
  }

  static String _buildWeeklyExplanation({
    required int windowDays,
    required double totalAlcohol,
    required double totalStdDrinks,
    required int alcoholFreeDays,
    required int? avgSleepAfterDrink,
    required int? avgSleepAlcoholFree,
    required int? avgRestingBpm,
    required int? avgPostDrinkBpm,
  }) {
    final parts = <String>[
      'Last ${windowDays}d: ${totalAlcohol.toStringAsFixed(1)} g (${totalStdDrinks.toStringAsFixed(1)} WHO drinks) with $alcoholFreeDays/$windowDays alcohol-free days.',
    ];

    if (avgSleepAfterDrink != null && avgSleepAlcoholFree != null) {
      final delta = avgSleepAfterDrink - avgSleepAlcoholFree;
      final sign = delta > 0 ? '+' : '';
      parts.add(
        'Sleep averaged ${HealthInsights.formatMinutes(avgSleepAfterDrink)} after drinks vs. ${HealthInsights.formatMinutes(avgSleepAlcoholFree)} alcohol-free ($sign${delta}m).',
      );
    }

    if (avgRestingBpm != null && avgPostDrinkBpm != null) {
      final delta = avgPostDrinkBpm - avgRestingBpm;
      final sign = delta > 0 ? '+' : '';
      parts.add(
        'Heart rate averaged $avgPostDrinkBpm bpm post-drink vs. $avgRestingBpm bpm resting/waking ($sign$delta bpm).',
      );
    }

    return parts.join(' ');
  }

  static int? _averageInt(List<int> values) {
    if (values.isEmpty) {
      return null;
    }
    final sum = values.fold<int>(0, (acc, v) => acc + v);
    return (sum / values.length).round();
  }

  static double _roundTwoDecimals(double value) {
    return (value * 100).roundToDouble() / 100;
  }
}
