import 'package:alcohol_health_app/core/utils/alcohol_calculator.dart';

class SampleDrinkEntry {
  const SampleDrinkEntry({
    required this.id,
    required this.name,
    required this.category,
    required this.volumeMl,
    required this.abvPercent,
    required this.consumedAtLabel,
  });

  final String id;
  final String name;
  final String category;
  final int volumeMl;
  final double abvPercent;
  final String consumedAtLabel;

  double get pureAlcoholGrams => AlcoholCalculator.calculatePureAlcoholGrams(
        volumeMl: volumeMl,
        abvPercent: abvPercent,
      );
}

class DailyAlcoholPoint {
  const DailyAlcoholPoint({
    required this.dayLabel,
    required this.pureAlcoholGrams,
    this.isToday = false,
  });

  final String dayLabel;
  final double pureAlcoholGrams;
  final bool isToday;
}

class SampleSleepSummary {
  const SampleSleepSummary({
    required this.durationMinutes,
    required this.bedtimeLabel,
    required this.wakeTimeLabel,
    required this.qualityRating,
  });

  final int durationMinutes;
  final String bedtimeLabel;
  final String wakeTimeLabel;
  final int qualityRating;

  String get formattedDuration {
    final hours = durationMinutes ~/ 60;
    final minutes = durationMinutes % 60;
    return '${hours}h ${minutes.toString().padLeft(2, '0')}m';
  }
}

class SampleHeartRateSummary {
  const SampleHeartRateSummary({
    required this.bpm,
    required this.contextLabel,
    required this.measuredAtLabel,
  });

  final int bpm;
  final String contextLabel;
  final String measuredAtLabel;
}

class HomeDashboardData {
  const HomeDashboardData({
    required this.dateLabel,
    required this.todayDrinks,
    required this.weeklyTrend,
    this.sleep,
    this.heartRate,
  });

  final String dateLabel;
  final List<SampleDrinkEntry> todayDrinks;
  final List<DailyAlcoholPoint> weeklyTrend;
  final SampleSleepSummary? sleep;
  final SampleHeartRateSummary? heartRate;

  double get todayPureAlcoholGrams {
    final sum = todayDrinks.fold<double>(
      0.0,
      (total, entry) => total + entry.pureAlcoholGrams,
    );
    return (sum * 100).roundToDouble() / 100;
  }

  double todayStandardDrinks(double standardDrinkGrams) {
    return AlcoholCalculator.calculateStandardDrinks(
      pureAlcoholGrams: todayPureAlcoholGrams,
      standardDrinkGrams: standardDrinkGrams,
    );
  }
}
