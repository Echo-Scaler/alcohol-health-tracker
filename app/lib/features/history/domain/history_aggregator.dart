import 'package:alcohol_health_app/core/utils/alcohol_calculator.dart';
import 'package:alcohol_health_app/features/drink_log/domain/drink_log.dart';
import 'package:alcohol_health_app/features/heart_rate/domain/heart_rate_record.dart';
import 'package:alcohol_health_app/features/history/domain/history_models.dart';
import 'package:alcohol_health_app/features/sleep/domain/sleep_record.dart';

/// Pure Dart aggregator for objective 7D/30D personal tracking summaries and
/// unified local-date timeline grouping. Contains zero medical verdicts.
abstract final class HistoryAggregator {
  static const List<String> _weekdayLabels = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  static const List<String> _monthLabels = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static HistorySummary buildSummary({
    required HistoryRange range,
    required List<DrinkLog> drinkLogs,
    required List<SleepRecord> sleepRecords,
    required List<HeartRateRecord> heartRateRecords,
    required double standardDrinkUnitGrams,
    DateTime? now,
  }) {
    final localNow = (now ?? DateTime.now()).toLocal();
    final todayStart = DateTime(localNow.year, localNow.month, localNow.day);
    final windowStart = todayStart.subtract(Duration(days: range.days - 1));
    final windowEndExclusive = todayStart.add(const Duration(days: 1));

    bool isInWindow(DateTime utcTime) {
      final local = utcTime.toLocal();
      return !local.isBefore(windowStart) && local.isBefore(windowEndExclusive);
    }

    final windowDrinks =
        drinkLogs.where((log) => isInWindow(log.consumedAt)).toList();
    final windowSleeps =
        sleepRecords.where((record) => isInWindow(record.sleepEndAt)).toList();
    final windowHeartRates = heartRateRecords
        .where((record) => isInWindow(record.measuredAt))
        .toList();

    final dailyPoints = <HistoryDailyPoint>[];
    var alcoholFreeDays = 0;

    for (var i = 0; i < range.days; i++) {
      final day = windowStart.add(Duration(days: i));
      final dayTotal = windowDrinks
          .where((log) => _isSameLocalDay(log.consumedAt.toLocal(), day))
          .fold<double>(0.0, (acc, log) => acc + log.pureAlcoholGrams);
      final roundedDayTotal = _roundTwoDecimals(dayTotal);
      if (roundedDayTotal == 0) {
        alcoholFreeDays++;
      }

      final label = range == HistoryRange.sevenDays
          ? _weekdayLabels[day.weekday - 1]
          : '${day.day}';

      dailyPoints.add(
        HistoryDailyPoint(
          localDate: day,
          label: label,
          pureAlcoholGrams: roundedDayTotal,
          isToday: i == range.days - 1,
        ),
      );
    }

    final totalAlcohol = _roundTwoDecimals(
      windowDrinks.fold<double>(0.0, (acc, log) => acc + log.pureAlcoholGrams),
    );
    final totalStandardDrinks = AlcoholCalculator.calculateStandardDrinks(
      pureAlcoholGrams: totalAlcohol,
      standardDrinkGrams: standardDrinkUnitGrams,
    );

    final avgSleepMinutes = windowSleeps.isEmpty
        ? null
        : (windowSleeps.fold<int>(0, (acc, r) => acc + r.durationMinutes) /
                windowSleeps.length)
            .round();

    final avgHeartRateBpm = windowHeartRates.isEmpty
        ? null
        : (windowHeartRates.fold<int>(0, (acc, r) => acc + r.bpm) /
                windowHeartRates.length)
            .round();

    return HistorySummary(
      range: range,
      totalPureAlcoholGrams: totalAlcohol,
      totalStandardDrinks: totalStandardDrinks,
      standardDrinkUnitGrams: standardDrinkUnitGrams,
      alcoholFreeDays: alcoholFreeDays,
      loggedDrinkCount: windowDrinks.length,
      averageSleepMinutes: avgSleepMinutes,
      sleepRecordCount: windowSleeps.length,
      averageHeartRateBpm: avgHeartRateBpm,
      heartRateRecordCount: windowHeartRates.length,
      dailyAlcoholPoints: dailyPoints,
    );
  }

  static List<HistoryDayGroup> buildTimeline({
    required HistoryRange range,
    required HistoryCategoryFilter filter,
    required List<DrinkLog> drinkLogs,
    required List<SleepRecord> sleepRecords,
    required List<HeartRateRecord> heartRateRecords,
    DateTime? now,
    DateTime? customStartDate,
    DateTime? customEndDate,
    DateTime? selectedDay,
    String searchQuery = '',
    String? drinkCategoryFilter,
    HistorySortOrder sortOrder = HistorySortOrder.newest,
  }) {
    final localNow = (now ?? DateTime.now()).toLocal();
    final todayStart = DateTime(localNow.year, localNow.month, localNow.day);

    final DateTime windowStart;
    final DateTime windowEndExclusive;
    if (selectedDay != null) {
      windowStart = DateTime(selectedDay.year, selectedDay.month, selectedDay.day);
      windowEndExclusive = windowStart.add(const Duration(days: 1));
    } else if (customStartDate != null && customEndDate != null) {
      windowStart = DateTime(
        customStartDate.year,
        customStartDate.month,
        customStartDate.day,
      );
      windowEndExclusive = DateTime(
        customEndDate.year,
        customEndDate.month,
        customEndDate.day,
      ).add(const Duration(days: 1));
    } else {
      windowStart = todayStart.subtract(Duration(days: range.days - 1));
      windowEndExclusive = todayStart.add(const Duration(days: 1));
    }

    final normalizedQuery = searchQuery.trim().toLowerCase();
    final normalizedDrinkCat =
        (drinkCategoryFilter == null || drinkCategoryFilter == 'all')
            ? null
            : drinkCategoryFilter;

    bool isInWindow(DateTime utcTime) {
      final local = utcTime.toLocal();
      return !local.isBefore(windowStart) && local.isBefore(windowEndExclusive);
    }

    final entries = <HistoryTimelineEntry>[];

    if (filter == HistoryCategoryFilter.all ||
        filter == HistoryCategoryFilter.drinks) {
      for (final log in drinkLogs) {
        if (!isInWindow(log.consumedAt)) continue;
        if (normalizedDrinkCat != null && log.category != normalizedDrinkCat) {
          continue;
        }
        if (normalizedQuery.isNotEmpty) {
          final nameHit = log.drinkName.toLowerCase().contains(normalizedQuery);
          final noteHit =
              (log.note ?? '').toLowerCase().contains(normalizedQuery);
          final catHit = log.category.toLowerCase().contains(normalizedQuery);
          if (!nameHit && !noteHit && !catHit) continue;
        }
        entries.add(
          HistoryTimelineEntry(
            id: 'drink_${log.id}',
            type: HistoryEntryType.drink,
            timestampUtc: log.consumedAt.toUtc(),
            syncStatus: log.syncStatus,
            drinkLog: log,
          ),
        );
      }
    }

    if ((filter == HistoryCategoryFilter.all ||
            filter == HistoryCategoryFilter.sleep) &&
        normalizedDrinkCat == null) {
      for (final record in sleepRecords) {
        if (!isInWindow(record.sleepEndAt)) continue;
        if (normalizedQuery.isNotEmpty) {
          final noteHit =
              (record.note ?? '').toLowerCase().contains(normalizedQuery);
          if (!noteHit && !'sleep'.contains(normalizedQuery)) continue;
        }
        entries.add(
          HistoryTimelineEntry(
            id: 'sleep_${record.id}',
            type: HistoryEntryType.sleep,
            timestampUtc: record.sleepEndAt.toUtc(),
            syncStatus: record.syncStatus,
            sleepRecord: record,
          ),
        );
      }
    }

    if ((filter == HistoryCategoryFilter.all ||
            filter == HistoryCategoryFilter.heartRate) &&
        normalizedDrinkCat == null) {
      for (final record in heartRateRecords) {
        if (!isInWindow(record.measuredAt)) continue;
        if (normalizedQuery.isNotEmpty) {
          final noteHit =
              (record.note ?? '').toLowerCase().contains(normalizedQuery);
          final ctxHit = record.context.toLowerCase().contains(normalizedQuery);
          if (!noteHit && !ctxHit && !'heart rate'.contains(normalizedQuery)) {
            continue;
          }
        }
        entries.add(
          HistoryTimelineEntry(
            id: 'hr_${record.id}',
            type: HistoryEntryType.heartRate,
            timestampUtc: record.measuredAt.toUtc(),
            syncStatus: record.syncStatus,
            heartRateRecord: record,
          ),
        );
      }
    }

    switch (sortOrder) {
      case HistorySortOrder.newest:
        entries.sort((a, b) => b.timestampUtc.compareTo(a.timestampUtc));
      case HistorySortOrder.oldest:
        entries.sort((a, b) => a.timestampUtc.compareTo(b.timestampUtc));
      case HistorySortOrder.highestAlcohol:
        entries.sort((a, b) {
          final cmp = (b.drinkLog?.pureAlcoholGrams ?? -1)
              .compareTo(a.drinkLog?.pureAlcoholGrams ?? -1);
          return cmp != 0 ? cmp : b.timestampUtc.compareTo(a.timestampUtc);
        });
      case HistorySortOrder.highestCost:
        entries.sort((a, b) {
          final cmp = (b.drinkLog?.costAmount ?? -1)
              .compareTo(a.drinkLog?.costAmount ?? -1);
          return cmp != 0 ? cmp : b.timestampUtc.compareTo(a.timestampUtc);
        });
    }

    final grouped = <DateTime, List<HistoryTimelineEntry>>{};
    for (final entry in entries) {
      final local = entry.timestampUtc.toLocal();
      final dayKey = DateTime(local.year, local.month, local.day);
      grouped.putIfAbsent(dayKey, () => <HistoryTimelineEntry>[]).add(entry);
    }

    final sortedDays = grouped.keys.toList()
      ..sort((a, b) => sortOrder == HistorySortOrder.oldest
          ? a.compareTo(b)
          : b.compareTo(a));

    return sortedDays.map((day) {
      final dayEntries = grouped[day]!;
      final dayAlcohol = _roundTwoDecimals(
        dayEntries.fold<double>(
          0.0,
          (acc, entry) => acc + (entry.drinkLog?.pureAlcoholGrams ?? 0.0),
        ),
      );
      return HistoryDayGroup(
        localDate: day,
        headerLabel: formatDayHeader(day, todayStart: todayStart),
        dayPureAlcoholGrams: dayAlcohol,
        entries: dayEntries,
      );
    }).toList();
  }

  static String formatDayHeader(
    DateTime localDay, {
    required DateTime todayStart,
  }) {
    final yesterdayStart = todayStart.subtract(const Duration(days: 1));
    final dateText =
        '${_monthLabels[localDay.month - 1]} ${localDay.day}';
    if (_isSameLocalDay(localDay, todayStart)) {
      return 'Today · $dateText';
    }
    if (_isSameLocalDay(localDay, yesterdayStart)) {
      return 'Yesterday · $dateText';
    }
    final weekday = _weekdayLabels[localDay.weekday - 1];
    return '$weekday, $dateText';
  }

  static bool _isSameLocalDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  static double _roundTwoDecimals(double value) {
    return (value * 100).roundToDouble() / 100;
  }
}
