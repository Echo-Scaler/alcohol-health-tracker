import 'package:alcohol_health_app/features/goals/data/goal_repository.dart';
import 'package:alcohol_health_app/features/goals/domain/user_goal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class GoalController extends AsyncNotifier<UserGoal?> {
  @override
  Future<UserGoal?> build() {
    return ref.read(goalRepositoryProvider).getGoal();
  }

  Future<void> refresh() async {
    state = AsyncValue.data(await ref.read(goalRepositoryProvider).getGoal());
  }

  Future<void> saveGoal({
    double? dailyMaxStandardDrinks,
    double? weeklyMaxStandardDrinks,
    required int weeklyAlcoholFreeDaysTarget,
    required bool isPaused,
  }) async {
    final current = state.asData?.value;
    final saved = await ref.read(goalRepositoryProvider).saveGoal(
          dailyMaxStandardDrinks: dailyMaxStandardDrinks,
          weeklyMaxStandardDrinks: weeklyMaxStandardDrinks,
          weeklyAlcoholFreeDaysTarget: weeklyAlcoholFreeDaysTarget,
          isPaused: isPaused,
          existingPausedAt: current?.pausedAt,
          wasPaused: current?.isPaused ?? false,
        );
    state = AsyncValue.data(saved);
  }

  Future<void> togglePause() async {
    final current = state.asData?.value;
    if (current == null) return;
    await saveGoal(
      dailyMaxStandardDrinks: current.dailyMaxStandardDrinks,
      weeklyMaxStandardDrinks: current.weeklyMaxStandardDrinks,
      weeklyAlcoholFreeDaysTarget: current.weeklyAlcoholFreeDaysTarget,
      isPaused: !current.isPaused,
    );
  }
}

final goalControllerProvider =
    AsyncNotifierProvider<GoalController, UserGoal?>(GoalController.new);
