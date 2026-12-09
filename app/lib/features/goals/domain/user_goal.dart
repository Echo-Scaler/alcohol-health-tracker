/// Personal alcohol & alcohol-free-day goal configured by the user.
///
/// Goals are strictly personal self-tracking intentions — never medical limits.
class UserGoal {
  const UserGoal({
    this.dailyMaxStandardDrinks,
    this.weeklyMaxStandardDrinks,
    required this.weeklyAlcoholFreeDaysTarget,
    required this.isPaused,
    this.pausedAt,
    this.currencyCode = 'JPY',
    this.avgSpendPerDrinkingDay,
    this.monthlySavingsGoal,
    required this.syncStatus,
    required this.updatedAt,
  });

  final double? dailyMaxStandardDrinks;
  final double? weeklyMaxStandardDrinks;
  final int weeklyAlcoholFreeDaysTarget;
  final bool isPaused;
  final DateTime? pausedAt;
  final String currencyCode;
  final double? avgSpendPerDrinkingDay;
  final double? monthlySavingsGoal;
  final String syncStatus;
  final DateTime updatedAt;

  UserGoal copyWith({
    double? dailyMaxStandardDrinks,
    bool clearDailyMax = false,
    double? weeklyMaxStandardDrinks,
    bool clearWeeklyMax = false,
    int? weeklyAlcoholFreeDaysTarget,
    bool? isPaused,
    DateTime? pausedAt,
    bool clearPausedAt = false,
    String? currencyCode,
    double? avgSpendPerDrinkingDay,
    bool clearAvgSpend = false,
    double? monthlySavingsGoal,
    bool clearMonthlySavingsGoal = false,
    String? syncStatus,
    DateTime? updatedAt,
  }) {
    return UserGoal(
      dailyMaxStandardDrinks: clearDailyMax
          ? null
          : (dailyMaxStandardDrinks ?? this.dailyMaxStandardDrinks),
      weeklyMaxStandardDrinks: clearWeeklyMax
          ? null
          : (weeklyMaxStandardDrinks ?? this.weeklyMaxStandardDrinks),
      weeklyAlcoholFreeDaysTarget:
          weeklyAlcoholFreeDaysTarget ?? this.weeklyAlcoholFreeDaysTarget,
      isPaused: isPaused ?? this.isPaused,
      pausedAt: clearPausedAt ? null : (pausedAt ?? this.pausedAt),
      currencyCode: currencyCode ?? this.currencyCode,
      avgSpendPerDrinkingDay: clearAvgSpend
          ? null
          : (avgSpendPerDrinkingDay ?? this.avgSpendPerDrinkingDay),
      monthlySavingsGoal: clearMonthlySavingsGoal
          ? null
          : (monthlySavingsGoal ?? this.monthlySavingsGoal),
      syncStatus: syncStatus ?? this.syncStatus,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': 'current',
      'daily_max_standard_drinks': dailyMaxStandardDrinks,
      'weekly_max_standard_drinks': weeklyMaxStandardDrinks,
      'weekly_alcohol_free_days_target': weeklyAlcoholFreeDaysTarget,
      'is_paused': isPaused ? 1 : 0,
      'paused_at': pausedAt?.toUtc().toIso8601String(),
      'currency_code': currencyCode,
      'avg_spend_per_drinking_day': avgSpendPerDrinkingDay,
      'monthly_savings_goal': monthlySavingsGoal,
      'sync_status': syncStatus,
      'updated_at': updatedAt.toUtc().toIso8601String(),
    };
  }

  factory UserGoal.fromMap(Map<String, Object?> map) {
    final pausedAtRaw = map['paused_at'] as String?;
    return UserGoal(
      dailyMaxStandardDrinks:
          (map['daily_max_standard_drinks'] as num?)?.toDouble(),
      weeklyMaxStandardDrinks:
          (map['weekly_max_standard_drinks'] as num?)?.toDouble(),
      weeklyAlcoholFreeDaysTarget:
          (map['weekly_alcohol_free_days_target'] as num?)?.toInt() ?? 2,
      isPaused: (map['is_paused'] as num?)?.toInt() == 1,
      pausedAt:
          pausedAtRaw != null ? DateTime.parse(pausedAtRaw).toUtc() : null,
      currencyCode: (map['currency_code'] as String?) ?? 'JPY',
      avgSpendPerDrinkingDay:
          (map['avg_spend_per_drinking_day'] as num?)?.toDouble(),
      monthlySavingsGoal: (map['monthly_savings_goal'] as num?)?.toDouble(),
      syncStatus: (map['sync_status'] as String?) ?? 'synced',
      updatedAt: DateTime.parse(map['updated_at'] as String).toUtc(),
    );
  }
}
