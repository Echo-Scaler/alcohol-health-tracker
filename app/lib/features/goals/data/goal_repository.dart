import 'package:alcohol_health_app/features/goals/data/goal_local_store.dart';
import 'package:alcohol_health_app/features/goals/domain/user_goal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class GoalRepository {
  GoalRepository({required this.localStore});

  final GoalLocalStore localStore;

  Future<UserGoal?> getGoal() => localStore.fetchGoal();

  Future<UserGoal> saveGoal({
    double? dailyMaxStandardDrinks,
    double? weeklyMaxStandardDrinks,
    required int weeklyAlcoholFreeDaysTarget,
    required bool isPaused,
    DateTime? existingPausedAt,
    bool wasPaused = false,
    String currencyCode = 'JPY',
    double? avgSpendPerDrinkingDay,
    double? monthlySavingsGoal,
  }) async {
    final nowUtc = DateTime.now().toUtc();
    DateTime? pausedAt = existingPausedAt;
    if (isPaused && !wasPaused) {
      pausedAt = nowUtc;
    } else if (!isPaused) {
      pausedAt = null;
    }

    final goal = UserGoal(
      dailyMaxStandardDrinks: dailyMaxStandardDrinks,
      weeklyMaxStandardDrinks: weeklyMaxStandardDrinks,
      weeklyAlcoholFreeDaysTarget: weeklyAlcoholFreeDaysTarget.clamp(0, 7),
      isPaused: isPaused,
      pausedAt: pausedAt,
      currencyCode: currencyCode,
      avgSpendPerDrinkingDay: avgSpendPerDrinkingDay,
      monthlySavingsGoal: monthlySavingsGoal,
      syncStatus: 'pending',
      updatedAt: nowUtc,
    );

    await localStore.upsertGoal(goal);
    return goal;
  }
}

final goalRepositoryProvider = Provider<GoalRepository>((ref) {
  return GoalRepository(
    localStore: ref.watch(goalLocalStoreProvider),
  );
});
