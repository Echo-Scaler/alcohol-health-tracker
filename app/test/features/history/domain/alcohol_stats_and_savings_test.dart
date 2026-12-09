import 'package:alcohol_health_app/features/drink_log/domain/drink_log.dart';
import 'package:alcohol_health_app/features/goals/domain/user_goal.dart';
import 'package:alcohol_health_app/features/history/domain/alcohol_stats_and_savings.dart';
import 'package:alcohol_health_app/features/history/domain/history_aggregator.dart';
import 'package:alcohol_health_app/features/history/domain/history_models.dart';
import 'package:flutter_test/flutter_test.dart';

DrinkLog _log({
  required String id,
  required String name,
  required String category,
  required double grams,
  required DateTime localTime,
  double? cost,
}) {
  final utc = localTime.toUtc();
  return DrinkLog(
    id: id,
    drinkName: name,
    category: category,
    volumeMl: 350,
    abvPercent: 5.0,
    pureAlcoholGrams: grams,
    costAmount: cost,
    consumedAt: utc,
    syncStatus: 'synced',
    isDeleted: false,
    createdAt: utc,
    updatedAt: utc,
  );
}

void main() {
  group('AlcoholStatsAndSavingsCalculator', () {
    final now = DateTime(2026, 12, 10, 18, 0);

    test('calculates month-over-month statistics and calendar cells accurately',
        () {
      final logs = [
        // Current month (Dec 2026): 2 drinking days out of 10 elapsed -> 8 alcohol-free days
        _log(
          id: 'd1',
          name: 'Asahi',
          category: 'beer',
          grams: 13.8,
          localTime: DateTime(2026, 12, 2, 19, 0),
          cost: 500,
        ),
        _log(
          id: 'd2',
          name: 'Wine',
          category: 'wine',
          grams: 14.2,
          localTime: DateTime(2026, 12, 8, 20, 0),
          cost: 1200,
        ),
        // Previous month (Nov 2026): 40g total
        _log(
          id: 'p1',
          name: 'Whisky',
          category: 'whisky',
          grams: 40.0,
          localTime: DateTime(2026, 11, 15, 21, 0),
          cost: 2000,
        ),
      ];

      final cells = AlcoholStatsAndSavingsCalculator.buildMonthlyCalendar(
        year: 2026,
        month: 12,
        drinkLogs: logs,
        now: now,
      );
      expect(cells.length, 31);
      expect(cells[1].pureAlcoholGrams, 13.8); // Dec 2
      expect(cells[2].isAlcoholFree, isTrue); // Dec 3
      expect(cells[10].isFuture, isTrue); // Dec 11

      final stats = AlcoholStatsAndSavingsCalculator.buildMonthlyStatistics(
        year: 2026,
        month: 12,
        drinkLogs: logs,
        standardDrinkUnitGrams: 10.0,
        now: now,
      );
      expect(stats.currentMonth.daysElapsed, 10);
      expect(stats.currentMonth.totalPureAlcoholGrams, 28.0);
      expect(stats.currentMonth.totalStandardDrinks, 2.8);
      expect(stats.currentMonth.drinkingDays, 2);
      expect(stats.currentMonth.alcoholFreeDays, 8);
      expect(stats.currentMonth.drinkingFrequencyPercent, 20.0);
      expect(stats.previousMonth.totalPureAlcoholGrams, 40.0);
      expect(stats.pureAlcoholDeltaGrams, -12.0);
      expect(stats.pureAlcoholDeltaPercent, -30.0);
    });

    test('computes financial spend, alcohol-free savings, and goal progress',
        () {
      final logs = [
        _log(
          id: 'd1',
          name: 'Beer',
          category: 'beer',
          grams: 13.8,
          localTime: DateTime(2026, 12, 2, 19, 0),
          cost: 800,
        ),
        _log(
          id: 'd2',
          name: 'Sake',
          category: 'sake',
          grams: 21.0,
          localTime: DateTime(2026, 12, 5, 20, 0),
          cost: 1200,
        ),
      ];

      final goal = UserGoal(
        weeklyAlcoholFreeDaysTarget: 3,
        isPaused: false,
        currencyCode: 'JPY',
        avgSpendPerDrinkingDay: 1500,
        monthlySavingsGoal: 20000,
        syncStatus: 'synced',
        updatedAt: now.toUtc(),
      );

      final savings = AlcoholStatsAndSavingsCalculator.buildFinancialSavings(
        year: 2026,
        month: 12,
        drinkLogs: logs,
        goal: goal,
        now: now,
      );

      expect(savings.monthlySpend, 2000.0);
      expect(savings.alcoholFreeDaysThisMonth, 8);
      expect(savings.estimatedMonthlySavings, 12000.0); // 8 * 1500
      expect(savings.goalProgressRatio, 0.6); // 12000 / 20000
      expect(FinancialSavingsReport.formatCurrency(12000, 'JPY'), '¥12,000');
    });

    test('HistoryAggregator supports search, drink category filter, and sort',
        () {
      final logs = [
        _log(
          id: 'a',
          name: 'Asahi Super Dry',
          category: 'beer',
          grams: 13.8,
          localTime: DateTime(2026, 12, 9, 19, 0),
          cost: 300,
        ),
        _log(
          id: 'b',
          name: 'Yamazaki Whisky',
          category: 'whisky',
          grams: 35.0,
          localTime: DateTime(2026, 12, 10, 21, 0),
          cost: 1800,
        ),
      ];

      final searched = HistoryAggregator.buildTimeline(
        range: HistoryRange.sevenDays,
        filter: HistoryCategoryFilter.drinks,
        drinkLogs: logs,
        sleepRecords: const [],
        heartRateRecords: const [],
        now: now,
        searchQuery: 'Yamazaki',
      );
      expect(searched.length, 1);
      expect(searched.first.entries.first.drinkLog?.id, 'b');

      final beerOnly = HistoryAggregator.buildTimeline(
        range: HistoryRange.sevenDays,
        filter: HistoryCategoryFilter.drinks,
        drinkLogs: logs,
        sleepRecords: const [],
        heartRateRecords: const [],
        now: now,
        drinkCategoryFilter: 'beer',
      );
      expect(beerOnly.length, 1);
      expect(beerOnly.first.entries.first.drinkLog?.id, 'a');

      final oldestFirst = HistoryAggregator.buildTimeline(
        range: HistoryRange.sevenDays,
        filter: HistoryCategoryFilter.drinks,
        drinkLogs: logs,
        sleepRecords: const [],
        heartRateRecords: const [],
        now: now,
        sortOrder: HistorySortOrder.oldest,
      );
      expect(oldestFirst.first.entries.first.drinkLog?.id, 'a');
    });
  });
}
