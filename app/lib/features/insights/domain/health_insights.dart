/// Dynamic daily snapshot for the user's current local calendar day.
class DailyInsightSnapshot {
  const DailyInsightSnapshot({
    required this.pureAlcoholGrams,
    required this.standardDrinks,
    required this.drinkCount,
    required this.hydrationReminderMl,
    required this.isHydrationCapped,
    required this.explanation,
    this.sleepMinutes,
    this.latestHeartRateBpm,
    this.latestHeartRateContext,
  });

  final double pureAlcoholGrams;
  final double standardDrinks;
  final int drinkCount;

  /// Safe non-medical hydration habit reminder (250 ml / std drink, capped at 1,500 ml).
  final int hydrationReminderMl;
  final bool isHydrationCapped;
  final int? sleepMinutes;
  final int? latestHeartRateBpm;
  final String? latestHeartRateContext;
  final String explanation;
}

/// Dynamic 7-day weekly overview with progressive Sleep & Heart Rate comparisons.
class WeeklyInsightSnapshot {
  const WeeklyInsightSnapshot({
    required this.totalPureAlcoholGrams,
    required this.totalStandardDrinks,
    required this.alcoholFreeDays,
    required this.drinkLogCount,
    required this.drinkNightSleepCount,
    required this.alcoholFreeSleepCount,
    required this.lateNightDrinkCount,
    required this.explanation,
    this.avgSleepMinutes,
    this.avgSleepAfterDrinkMinutes,
    this.avgSleepAlcoholFreeMinutes,
    this.avgHeartRateBpm,
    this.avgRestingBaselineBpm,
    this.avgPostDrinkBpm,
  });

  final double totalPureAlcoholGrams;
  final double totalStandardDrinks;
  final int alcoholFreeDays;
  final int drinkLogCount;
  final int? avgSleepMinutes;
  final int? avgSleepAfterDrinkMinutes;
  final int? avgSleepAlcoholFreeMinutes;
  final int drinkNightSleepCount;
  final int alcoholFreeSleepCount;
  final int lateNightDrinkCount;
  final int? avgHeartRateBpm;
  final int? avgRestingBaselineBpm;
  final int? avgPostDrinkBpm;
  final String explanation;

  int? get sleepDeltaMinutes {
    if (avgSleepAfterDrinkMinutes == null ||
        avgSleepAlcoholFreeMinutes == null) {
      return null;
    }
    return avgSleepAfterDrinkMinutes! - avgSleepAlcoholFreeMinutes!;
  }

  int? get heartRateDeltaBpm {
    if (avgRestingBaselineBpm == null || avgPostDrinkBpm == null) {
      return null;
    }
    return avgPostDrinkBpm! - avgRestingBaselineBpm!;
  }

  bool get hasSleepComparison =>
      avgSleepAfterDrinkMinutes != null && avgSleepAlcoholFreeMinutes != null;

  bool get hasHeartRateComparison =>
      avgRestingBaselineBpm != null && avgPostDrinkBpm != null;
}

/// Objective personal tracking insights derived strictly from the user's own
/// logged drinks, sleep sessions, and heart rate readings.
///
/// Contains zero medical scores, diagnoses, or "safe/unsafe" verdicts.
class HealthInsights {
  const HealthInsights({
    required this.daily,
    required this.weekly,
    required this.alcoholFreeStreakDays,
    required this.standardDrinkUnitGrams,
  });

  final DailyInsightSnapshot daily;
  final WeeklyInsightSnapshot weekly;

  /// Consecutive local calendar days with 0g pure alcohol logged.
  final int alcoholFreeStreakDays;
  final double standardDrinkUnitGrams;

  // Backward-compatible convenience getters
  double get todayPureAlcoholGrams => daily.pureAlcoholGrams;
  double get todayStandardDrinks => daily.standardDrinks;
  int get todayHydrationMl => daily.hydrationReminderMl;
  int? get avgSleepAfterDrinkMinutes => weekly.avgSleepAfterDrinkMinutes;
  int? get avgSleepAlcoholFreeMinutes => weekly.avgSleepAlcoholFreeMinutes;
  int get drinkNightSleepCount => weekly.drinkNightSleepCount;
  int get alcoholFreeSleepCount => weekly.alcoholFreeSleepCount;
  int get lateNightDrinkCount => weekly.lateNightDrinkCount;
  int? get avgRestingBaselineBpm => weekly.avgRestingBaselineBpm;
  int? get avgPostDrinkBpm => weekly.avgPostDrinkBpm;
  int? get sleepDeltaMinutes => weekly.sleepDeltaMinutes;
  int? get heartRateDeltaBpm => weekly.heartRateDeltaBpm;
  bool get hasSleepComparison => weekly.hasSleepComparison;
  bool get hasHeartRateComparison => weekly.hasHeartRateComparison;

  static String formatMinutes(int? minutes) {
    if (minutes == null) {
      return '--';
    }
    final h = minutes ~/ 60;
    final m = minutes % 60;
    return '${h}h ${m.toString().padLeft(2, '0')}m';
  }
}
