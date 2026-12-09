/// Objective personal tracking insights derived strictly from the user's own
/// logged drinks, sleep sessions, and heart rate readings.
///
/// Contains zero medical scores, diagnoses, or "safe/unsafe" verdicts.
class HealthInsights {
  const HealthInsights({
    required this.todayPureAlcoholGrams,
    required this.todayStandardDrinks,
    required this.todayHydrationMl,
    required this.alcoholFreeStreakDays,
    required this.drinkNightSleepCount,
    required this.alcoholFreeSleepCount,
    required this.lateNightDrinkCount,
    this.avgSleepAfterDrinkMinutes,
    this.avgSleepAlcoholFreeMinutes,
    this.avgRestingBaselineBpm,
    this.avgPostDrinkBpm,
  });

  final double todayPureAlcoholGrams;
  final double todayStandardDrinks;

  /// Non-medical general hydration habit reference: ~250 ml per standard drink.
  final int todayHydrationMl;

  /// Consecutive local calendar days with 0g pure alcohol logged.
  final int alcoholFreeStreakDays;

  final int? avgSleepAfterDrinkMinutes;
  final int? avgSleepAlcoholFreeMinutes;
  final int drinkNightSleepCount;
  final int alcoholFreeSleepCount;

  /// Drinks logged within 3 hours before a recorded sleep start time.
  final int lateNightDrinkCount;

  /// Average BPM for `resting` and `waking` context readings.
  final int? avgRestingBaselineBpm;

  /// Average BPM for `post_drink` context readings.
  final int? avgPostDrinkBpm;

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

  static String formatMinutes(int? minutes) {
    if (minutes == null) {
      return '--';
    }
    final h = minutes ~/ 60;
    final m = minutes % 60;
    return '${h}h ${m.toString().padLeft(2, '0')}m';
  }
}
