import 'package:alcohol_health_app/core/utils/alcohol_calculator.dart';
import 'package:alcohol_health_app/features/drink_log/domain/drink_log.dart';
import 'package:alcohol_health_app/features/heart_rate/domain/heart_rate_record.dart';
import 'package:alcohol_health_app/features/insights/domain/health_insights.dart';
import 'package:alcohol_health_app/features/sleep/domain/sleep_record.dart';

/// Pure-Dart analyzer comparing the user's own alcohol, sleep, and heart rate
/// records across a chronological window (default 30 days).
///
/// Key accuracy rules:
/// - Drinks are matched to overnight sleep using an 18-hour pre-sleep window
///   (`[sleepStartAt - 18h, sleepEndAt]`) rather than naive calendar-day matching.
/// - Heart rate separates `resting`/`waking` baseline from `post_drink` readings.
/// - Hydration reference uses a transparent non-medical habit ratio
///   (250 ml water per standard drink).
abstract final class HealthInsightsAnalyzer {
  static const int hydrationMlPerStandardDrink = 250;
  static const Duration _sleepAttributionLookback = Duration(hours: 18);
  static const Duration _lateDrinkThreshold = Duration(hours: 3);

  static HealthInsights analyze({
    required List<DrinkLog> drinkLogs,
    required List<SleepRecord> sleepRecords,
    required List<HeartRateRecord> heartRateRecords,
    required double standardDrinkUnitGrams,
    int windowDays = 30,
    DateTime? now,
  }) {
    final localNow = (now ?? DateTime.now()).toLocal();
    final todayStart = DateTime(localNow.year, localNow.month, localNow.day);
    final windowStart = todayStart.subtract(Duration(days: windowDays - 1));
    final windowEndExclusive = todayStart.add(const Duration(days: 1));

    bool isInWindow(DateTime utcTime) {
      final local = utcTime.toLocal();
      return !local.isBefore(windowStart) && local.isBefore(windowEndExclusive);
    }

    final windowDrinks =
        drinkLogs.where((d) => isInWindow(d.consumedAt)).toList();
    final windowSleeps =
        sleepRecords.where((s) => isInWindow(s.sleepEndAt)).toList();
    final windowHeartRates =
        heartRateRecords.where((h) => isInWindow(h.measuredAt)).toList();

    // 1. Today's dosage & general hydration habit reference
    final todayDrinks = windowDrinks.where((d) {
      final local = d.consumedAt.toLocal();
      return local.year == todayStart.year &&
          local.month == todayStart.month &&
          local.day == todayStart.day;
    });
    final todayPureAlcohol = _roundTwoDecimals(
      todayDrinks.fold<double>(0.0, (acc, d) => acc + d.pureAlcoholGrams),
    );
    final todayStandardDrinks = AlcoholCalculator.calculateStandardDrinks(
      pureAlcoholGrams: todayPureAlcohol,
      standardDrinkGrams: standardDrinkUnitGrams,
    );
    final todayHydrationMl = todayStandardDrinks > 0
        ? (todayStandardDrinks * hydrationMlPerStandardDrink).round()
        : 0;

    // 2. Alcohol-free streak (consecutive local days with 0g logged, up to windowDays)
    var streak = 0;
    for (var dayOffset = 0; dayOffset < windowDays; dayOffset++) {
      final day = todayStart.subtract(Duration(days: dayOffset));
      final hadAlcohol = windowDrinks.any((d) {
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

    // 3. Chronological 18h drink-to-sleep attribution & 3h pre-bedtime timing check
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

    final avgSleepAfterDrink = _averageInt(drinkNightDurations);
    final avgSleepAlcoholFree = _averageInt(alcoholFreeDurations);

    // 4. Heart rate baseline (`resting` / `waking`) vs `post_drink` separation
    final baselineBpms = windowHeartRates
        .where((h) => h.context == 'resting' || h.context == 'waking')
        .map((h) => h.bpm)
        .toList();
    final postDrinkBpms = windowHeartRates
        .where((h) => h.context == 'post_drink')
        .map((h) => h.bpm)
        .toList();

    return HealthInsights(
      todayPureAlcoholGrams: todayPureAlcohol,
      todayStandardDrinks: todayStandardDrinks,
      todayHydrationMl: todayHydrationMl,
      alcoholFreeStreakDays: streak,
      avgSleepAfterDrinkMinutes: avgSleepAfterDrink,
      avgSleepAlcoholFreeMinutes: avgSleepAlcoholFree,
      drinkNightSleepCount: drinkNightDurations.length,
      alcoholFreeSleepCount: alcoholFreeDurations.length,
      lateNightDrinkCount: lateNightDrinkCount,
      avgRestingBaselineBpm: _averageInt(baselineBpms),
      avgPostDrinkBpm: _averageInt(postDrinkBpms),
    );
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
