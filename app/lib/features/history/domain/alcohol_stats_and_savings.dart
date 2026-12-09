import 'package:alcohol_health_app/core/utils/alcohol_calculator.dart';
import 'package:alcohol_health_app/features/drink_log/domain/drink_log.dart';
import 'package:alcohol_health_app/features/goals/domain/user_goal.dart';

class MonthlyCalendarDayCell {
  const MonthlyCalendarDayCell({
    required this.localDate,
    required this.pureAlcoholGrams,
    required this.drinkCount,
    required this.totalCost,
    required this.isToday,
    required this.isFuture,
  });

  final DateTime localDate;
  final double pureAlcoholGrams;
  final int drinkCount;
  final double totalCost;
  final bool isToday;
  final bool isFuture;

  bool get isAlcoholFree => !isFuture && pureAlcoholGrams <= 0;
}

class MonthlyAlcoholSnapshot {
  const MonthlyAlcoholSnapshot({
    required this.year,
    required this.month,
    required this.daysElapsed,
    required this.totalPureAlcoholGrams,
    required this.totalStandardDrinks,
    required this.drinkingDays,
    required this.alcoholFreeDays,
    required this.totalSpend,
  });

  final int year;
  final int month;
  final int daysElapsed;
  final double totalPureAlcoholGrams;
  final double totalStandardDrinks;
  final int drinkingDays;
  final int alcoholFreeDays;
  final double totalSpend;

  double get standardDrinksPerDay =>
      daysElapsed > 0 ? _roundTwo(totalStandardDrinks / daysElapsed) : 0.0;

  double get standardDrinksPerWeek =>
      daysElapsed > 0 ? _roundTwo(totalStandardDrinks / (daysElapsed / 7.0)) : 0.0;

  double get avgGramsPerDay =>
      daysElapsed > 0 ? _roundTwo(totalPureAlcoholGrams / daysElapsed) : 0.0;

  double get avgGramsPerDrinkingDay =>
      drinkingDays > 0 ? _roundTwo(totalPureAlcoholGrams / drinkingDays) : 0.0;

  double get drinkingFrequencyPercent =>
      daysElapsed > 0 ? _roundOne((drinkingDays / daysElapsed) * 100.0) : 0.0;

  static double _roundTwo(double v) => (v * 100).roundToDouble() / 100;
  static double _roundOne(double v) => (v * 10).roundToDouble() / 10;
}

class AlcoholStatisticsReport {
  const AlcoholStatisticsReport({
    required this.currentMonth,
    required this.previousMonth,
    required this.standardDrinkUnitGrams,
  });

  final MonthlyAlcoholSnapshot currentMonth;
  final MonthlyAlcoholSnapshot previousMonth;
  final double standardDrinkUnitGrams;

  double get pureAlcoholDeltaGrams =>
      ((currentMonth.totalPureAlcoholGrams -
                  previousMonth.totalPureAlcoholGrams) *
              100)
          .roundToDouble() /
      100;

  int get alcoholFreeDaysDelta =>
      currentMonth.alcoholFreeDays - previousMonth.alcoholFreeDays;

  double? get pureAlcoholDeltaPercent {
    if (previousMonth.totalPureAlcoholGrams <= 0) {
      return null;
    }
    final pct = ((currentMonth.totalPureAlcoholGrams -
                previousMonth.totalPureAlcoholGrams) /
            previousMonth.totalPureAlcoholGrams) *
        100;
    return (pct * 10).roundToDouble() / 10;
  }
}

class FinancialSavingsReport {
  const FinancialSavingsReport({
    required this.currencyCode,
    required this.monthlySpend,
    required this.totalLoggedSpend,
    required this.alcoholFreeDaysThisMonth,
    required this.effectiveDailySpendBaseline,
    required this.estimatedMonthlySavings,
    required this.monthlySavingsGoal,
    required this.usesAutoEstimatedBaseline,
  });

  final String currencyCode;
  final double monthlySpend;
  final double totalLoggedSpend;
  final int alcoholFreeDaysThisMonth;
  final double effectiveDailySpendBaseline;
  final double estimatedMonthlySavings;
  final double? monthlySavingsGoal;
  final bool usesAutoEstimatedBaseline;

  double? get goalProgressRatio {
    final goal = monthlySavingsGoal;
    if (goal == null || goal <= 0) {
      return null;
    }
    return (estimatedMonthlySavings / goal).clamp(0.0, 1.0);
  }

  static String formatCurrency(double amount, String currencyCode) {
    final symbol = switch (currencyCode.toUpperCase()) {
      'JPY' => '¥',
      'USD' => '\$',
      'EUR' => '€',
      'GBP' => '£',
      'MMK' => 'MMK ',
      _ => '$currencyCode ',
    };
    final isWhole = currencyCode == 'JPY' ||
        currencyCode == 'MMK' ||
        amount == amount.roundToDouble();
    final formatted = isWhole
        ? _withThousands(amount.round().toString())
        : amount.toStringAsFixed(2);
    return '$symbol$formatted';
  }

  static String _withThousands(String digits) {
    final negative = digits.startsWith('-');
    final raw = negative ? digits.substring(1) : digits;
    final buffer = StringBuffer();
    for (var i = 0; i < raw.length; i++) {
      final remaining = raw.length - i;
      buffer.write(raw[i]);
      if (remaining > 1 && remaining % 3 == 1) {
        buffer.write(',');
      }
    }
    return negative ? '-${buffer.toString()}' : buffer.toString();
  }
}

abstract final class AlcoholStatsAndSavingsCalculator {
  static List<MonthlyCalendarDayCell> buildMonthlyCalendar({
    required int year,
    required int month,
    required List<DrinkLog> drinkLogs,
    DateTime? now,
  }) {
    final localNow = (now ?? DateTime.now()).toLocal();
    final todayStart = DateTime(localNow.year, localNow.month, localNow.day);
    final daysInMonth = DateTime(year, month + 1, 0).day;

    return List.generate(daysInMonth, (index) {
      final day = DateTime(year, month, index + 1);
      final dayLogs = drinkLogs.where((log) {
        final local = log.consumedAt.toLocal();
        return local.year == day.year &&
            local.month == day.month &&
            local.day == day.day;
      }).toList();

      final totalGrams = _roundTwo(
        dayLogs.fold<double>(0.0, (acc, log) => acc + log.pureAlcoholGrams),
      );
      final totalCost = _roundTwo(
        dayLogs.fold<double>(0.0, (acc, log) => acc + (log.costAmount ?? 0.0)),
      );

      return MonthlyCalendarDayCell(
        localDate: day,
        pureAlcoholGrams: totalGrams,
        drinkCount: dayLogs.length,
        totalCost: totalCost,
        isToday: day.year == todayStart.year &&
            day.month == todayStart.month &&
            day.day == todayStart.day,
        isFuture: day.isAfter(todayStart),
      );
    });
  }

  static AlcoholStatisticsReport buildMonthlyStatistics({
    required int year,
    required int month,
    required List<DrinkLog> drinkLogs,
    required double standardDrinkUnitGrams,
    DateTime? now,
  }) {
    final current = _buildMonthSnapshot(
      year: year,
      month: month,
      drinkLogs: drinkLogs,
      standardDrinkUnitGrams: standardDrinkUnitGrams,
      now: now,
    );

    final prevDate = DateTime(year, month - 1, 1);
    final previous = _buildMonthSnapshot(
      year: prevDate.year,
      month: prevDate.month,
      drinkLogs: drinkLogs,
      standardDrinkUnitGrams: standardDrinkUnitGrams,
      now: now,
    );

    return AlcoholStatisticsReport(
      currentMonth: current,
      previousMonth: previous,
      standardDrinkUnitGrams: standardDrinkUnitGrams,
    );
  }

  static FinancialSavingsReport buildFinancialSavings({
    required int year,
    required int month,
    required List<DrinkLog> drinkLogs,
    required UserGoal? goal,
    DateTime? now,
  }) {
    final currencyCode = goal?.currencyCode ?? 'JPY';
    final snapshot = _buildMonthSnapshot(
      year: year,
      month: month,
      drinkLogs: drinkLogs,
      standardDrinkUnitGrams: 10.0,
      now: now,
    );

    final totalLoggedSpend = _roundTwo(
      drinkLogs.fold<double>(0.0, (acc, log) => acc + (log.costAmount ?? 0.0)),
    );

    // Derive average spend per drinking day from user's configured baseline or logged costs.
    double baseline = goal?.avgSpendPerDrinkingDay ?? 0.0;
    var usesAutoBaseline = false;
    if (baseline <= 0) {
      final spendByDay = <String, double>{};
      for (final log in drinkLogs) {
        final cost = log.costAmount;
        if (cost != null && cost > 0) {
          final local = log.consumedAt.toLocal();
          final key = '${local.year}-${local.month}-${local.day}';
          spendByDay[key] = (spendByDay[key] ?? 0.0) + cost;
        }
      }
      if (spendByDay.isNotEmpty) {
        final sum = spendByDay.values.fold<double>(0.0, (a, b) => a + b);
        baseline = _roundTwo(sum / spendByDay.length);
        usesAutoBaseline = true;
      }
    }

    final estimatedSavings = _roundTwo(snapshot.alcoholFreeDays * baseline);

    return FinancialSavingsReport(
      currencyCode: currencyCode,
      monthlySpend: snapshot.totalSpend,
      totalLoggedSpend: totalLoggedSpend,
      alcoholFreeDaysThisMonth: snapshot.alcoholFreeDays,
      effectiveDailySpendBaseline: baseline,
      estimatedMonthlySavings: estimatedSavings,
      monthlySavingsGoal: goal?.monthlySavingsGoal,
      usesAutoEstimatedBaseline: usesAutoBaseline,
    );
  }

  static MonthlyAlcoholSnapshot _buildMonthSnapshot({
    required int year,
    required int month,
    required List<DrinkLog> drinkLogs,
    required double standardDrinkUnitGrams,
    DateTime? now,
  }) {
    final localNow = (now ?? DateTime.now()).toLocal();
    final todayStart = DateTime(localNow.year, localNow.month, localNow.day);
    final daysInMonth = DateTime(year, month + 1, 0).day;

    final int daysElapsed;
    if (year > todayStart.year ||
        (year == todayStart.year && month > todayStart.month)) {
      daysElapsed = 0;
    } else if (year == todayStart.year && month == todayStart.month) {
      daysElapsed = todayStart.day;
    } else {
      daysElapsed = daysInMonth;
    }

    final monthLogs = drinkLogs.where((log) {
      final local = log.consumedAt.toLocal();
      return local.year == year && local.month == month;
    }).toList();

    final drinkingDayNumbers = <int>{};
    for (final log in monthLogs) {
      if (log.pureAlcoholGrams > 0) {
        final dayNum = log.consumedAt.toLocal().day;
        if (dayNum <= daysElapsed) {
          drinkingDayNumbers.add(dayNum);
        }
      }
    }

    final totalAlcohol = _roundTwo(
      monthLogs.fold<double>(0.0, (acc, log) => acc + log.pureAlcoholGrams),
    );
    final totalStandardDrinks = AlcoholCalculator.calculateStandardDrinks(
      pureAlcoholGrams: totalAlcohol,
      standardDrinkGrams: standardDrinkUnitGrams,
    );
    final totalSpend = _roundTwo(
      monthLogs.fold<double>(0.0, (acc, log) => acc + (log.costAmount ?? 0.0)),
    );

    final drinkingDays = drinkingDayNumbers.length;
    final alcoholFreeDays =
        (daysElapsed - drinkingDays).clamp(0, daysElapsed);

    return MonthlyAlcoholSnapshot(
      year: year,
      month: month,
      daysElapsed: daysElapsed,
      totalPureAlcoholGrams: totalAlcohol,
      totalStandardDrinks: totalStandardDrinks,
      drinkingDays: drinkingDays,
      alcoholFreeDays: alcoholFreeDays,
      totalSpend: totalSpend,
    );
  }

  static double _roundTwo(double value) => (value * 100).roundToDouble() / 100;
}
