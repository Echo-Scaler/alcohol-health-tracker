import 'package:alcohol_health_app/features/drink_log/domain/drink_log.dart';
import 'package:alcohol_health_app/features/goals/domain/goal_progress_evaluator.dart';
import 'package:alcohol_health_app/features/goals/domain/user_goal.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final referenceNow = DateTime(2026, 12, 9, 18, 0);

  DrinkLog makeLog({
    required String id,
    required double pureAlcoholGrams,
    required DateTime consumedAt,
  }) {
    return DrinkLog(
      id: id,
      drinkName: 'Beer',
      category: 'beer',
      volumeMl: 500,
      abvPercent: 5.0,
      pureAlcoholGrams: pureAlcoholGrams,
      consumedAt: consumedAt.toUtc(),
      syncStatus: 'synced',
      isDeleted: false,
      createdAt: consumedAt.toUtc(),
      updatedAt: consumedAt.toUtc(),
    );
  }

  UserGoal makeGoal({
    double? daily = 2.0,
    double? weekly = 10.0,
    int afDays = 3,
    bool isPaused = false,
  }) {
    return UserGoal(
      dailyMaxStandardDrinks: daily,
      weeklyMaxStandardDrinks: weekly,
      weeklyAlcoholFreeDaysTarget: afDays,
      isPaused: isPaused,
      syncStatus: 'synced',
      updatedAt: referenceNow.toUtc(),
    );
  }

  test('celebrates alcohol-free milestone when target is met and today is 0', () {
    final snapshot = GoalProgressEvaluator.evaluate(
      goal: makeGoal(afDays: 4),
      drinkLogs: [
        makeLog(
          id: '1',
          pureAlcoholGrams: 15.0,
          consumedAt: DateTime(2026, 12, 7, 20, 0),
        ),
        makeLog(
          id: '2',
          pureAlcoholGrams: 15.0,
          consumedAt: DateTime(2026, 12, 5, 20, 0),
        ),
      ],
      standardDrinkUnitGrams: 10.0,
      referenceNow: referenceNow,
    );

    expect(snapshot.todayStandardDrinks, 0.0);
    expect(snapshot.weeklyStandardDrinks, 3.0);
    expect(snapshot.weeklyAlcoholFreeDays, 5);
    expect(snapshot.alcoholFreeTargetMet, isTrue);
    expect(snapshot.tone, GoalEncouragementTone.celebrating);
  });

  test('returns warm gentle reflection (never punitive) when daily target exceeded', () {
    final snapshot = GoalProgressEvaluator.evaluate(
      goal: makeGoal(daily: 2.0, weekly: 10.0),
      drinkLogs: [
        makeLog(
          id: '1',
          pureAlcoholGrams: 35.0, // 3.5 std drinks
          consumedAt: DateTime(2026, 12, 9, 17, 0),
        ),
      ],
      standardDrinkUnitGrams: 10.0,
      referenceNow: referenceNow,
    );

    expect(snapshot.dailyExceeded, isTrue);
    expect(snapshot.tone, GoalEncouragementTone.gentleReflection);
    expect(
      snapshot.encouragementMessage.toLowerCase(),
      isNot(contains('failed')),
    );
    expect(
      snapshot.encouragementMessage.toLowerCase(),
      isNot(contains('unsafe')),
    );
  });

  test('returns paused tone when goal is paused', () {
    final snapshot = GoalProgressEvaluator.evaluate(
      goal: makeGoal(isPaused: true),
      drinkLogs: const [],
      standardDrinkUnitGrams: 10.0,
      referenceNow: referenceNow,
    );

    expect(snapshot.tone, GoalEncouragementTone.paused);
    expect(snapshot.encouragementTitle, contains('paused'));
  });
}
