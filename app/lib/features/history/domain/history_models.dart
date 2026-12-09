import 'package:alcohol_health_app/features/drink_log/domain/drink_log.dart';
import 'package:alcohol_health_app/features/heart_rate/domain/heart_rate_record.dart';
import 'package:alcohol_health_app/features/sleep/domain/sleep_record.dart';

enum HistoryRange {
  sevenDays(days: 7, shortLabel: '7D', title: 'Last 7 Days'),
  thirtyDays(days: 30, shortLabel: '30D', title: 'Last 30 Days');

  const HistoryRange({
    required this.days,
    required this.shortLabel,
    required this.title,
  });

  final int days;
  final String shortLabel;
  final String title;
}

enum HistoryCategoryFilter {
  all(label: 'All'),
  drinks(label: 'Drinks'),
  sleep(label: 'Sleep'),
  heartRate(label: 'Heart Rate');

  const HistoryCategoryFilter({required this.label});

  final String label;
}

enum HistorySortOrder {
  newest(label: 'Newest'),
  oldest(label: 'Oldest'),
  highestAlcohol(label: 'Highest Alcohol'),
  highestCost(label: 'Highest Cost');

  const HistorySortOrder({required this.label});

  final String label;
}

enum HistoryEntryType {
  drink,
  sleep,
  heartRate,
}

class HistoryDailyPoint {
  const HistoryDailyPoint({
    required this.localDate,
    required this.label,
    required this.pureAlcoholGrams,
    required this.isToday,
  });

  final DateTime localDate;
  final String label;
  final double pureAlcoholGrams;
  final bool isToday;
}

class HistorySummary {
  const HistorySummary({
    required this.range,
    required this.totalPureAlcoholGrams,
    required this.totalStandardDrinks,
    required this.standardDrinkUnitGrams,
    required this.alcoholFreeDays,
    required this.loggedDrinkCount,
    required this.averageSleepMinutes,
    required this.sleepRecordCount,
    required this.averageHeartRateBpm,
    required this.heartRateRecordCount,
    required this.dailyAlcoholPoints,
  });

  final HistoryRange range;
  final double totalPureAlcoholGrams;
  final double totalStandardDrinks;
  final double standardDrinkUnitGrams;
  final int alcoholFreeDays;
  final int loggedDrinkCount;
  final int? averageSleepMinutes;
  final int sleepRecordCount;
  final int? averageHeartRateBpm;
  final int heartRateRecordCount;
  final List<HistoryDailyPoint> dailyAlcoholPoints;

  String get formattedAverageSleep {
    final minutes = averageSleepMinutes;
    if (minutes == null) {
      return '--';
    }
    final hours = minutes ~/ 60;
    final rem = minutes % 60;
    return '${hours}h ${rem.toString().padLeft(2, '0')}m';
  }
}

class HistoryTimelineEntry {
  const HistoryTimelineEntry({
    required this.id,
    required this.type,
    required this.timestampUtc,
    required this.syncStatus,
    this.drinkLog,
    this.sleepRecord,
    this.heartRateRecord,
  });

  final String id;
  final HistoryEntryType type;
  final DateTime timestampUtc;
  final String syncStatus;
  final DrinkLog? drinkLog;
  final SleepRecord? sleepRecord;
  final HeartRateRecord? heartRateRecord;

  bool get isPendingSync => syncStatus == 'pending';
}

class HistoryDayGroup {
  const HistoryDayGroup({
    required this.localDate,
    required this.headerLabel,
    required this.dayPureAlcoholGrams,
    required this.entries,
  });

  final DateTime localDate;
  final String headerLabel;
  final double dayPureAlcoholGrams;
  final List<HistoryTimelineEntry> entries;
}
