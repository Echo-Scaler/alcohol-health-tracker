import 'package:alcohol_health_app/core/utils/alcohol_calculator.dart';
import 'package:alcohol_health_app/features/drink_log/domain/drink_log.dart';
import 'package:alcohol_health_app/features/goals/domain/user_goal.dart';

enum GoalEncouragementTone {
  paused,
  celebrating,
  onTrack,
  gentleReflection,
}

class GoalProgressSnapshot {
  const GoalProgressSnapshot({
    required this.goal,
    required this.todayStandardDrinks,
    required this.weeklyStandardDrinks,
    required this.weeklyAlcoholFreeDays,
    required this.dailyExceeded,
    required this.weeklyExceeded,
    required this.alcoholFreeTargetMet,
    required this.tone,
    required this.encouragementTitle,
    required this.encouragementMessage,
  });

  final UserGoal goal;
  final double todayStandardDrinks;
  final double weeklyStandardDrinks;
  final int weeklyAlcoholFreeDays;
  final bool dailyExceeded;
  final bool weeklyExceeded;
  final bool alcoholFreeTargetMet;
  final GoalEncouragementTone tone;
  final String encouragementTitle;
  final String encouragementMessage;

  double get dailyProgress {
    final limit = goal.dailyMaxStandardDrinks;
    if (limit == null || limit <= 0) {
      return todayStandardDrinks > 0 ? 1.0 : 0.0;
    }
    return (todayStandardDrinks / limit).clamp(0.0, 1.0);
  }

  double get weeklyProgress {
    final limit = goal.weeklyMaxStandardDrinks;
    if (limit == null || limit <= 0) {
      return weeklyStandardDrinks > 0 ? 1.0 : 0.0;
    }
    return (weeklyStandardDrinks / limit).clamp(0.0, 1.0);
  }

  double get alcoholFreeProgress {
    final target = goal.weeklyAlcoholFreeDaysTarget;
    if (target <= 0) {
      return 1.0;
    }
    return (weeklyAlcoholFreeDays / target).clamp(0.0, 1.0);
  }
}

/// Evaluates personal goal progress with warm, non-judgmental encouragement.
///
/// Strictly avoids punitive language, red shame states, or medical verdicts.
abstract final class GoalProgressEvaluator {
  static GoalProgressSnapshot evaluate({
    required UserGoal goal,
    required List<DrinkLog> drinkLogs,
    required double standardDrinkUnitGrams,
    DateTime? referenceNow,
  }) {
    final nowLocal = (referenceNow ?? DateTime.now()).toLocal();
    final todayStart = DateTime(nowLocal.year, nowLocal.month, nowLocal.day);
    final windowStart = todayStart.subtract(const Duration(days: 6));

    double todayGrams = 0;
    double weeklyGrams = 0;
    final drinkingDayKeys = <String>{};

    for (final log in drinkLogs) {
      if (log.isDeleted) continue;
      final local = log.consumedAt.toLocal();
      final day = DateTime(local.year, local.month, local.day);
      if (day.isBefore(windowStart) || day.isAfter(todayStart)) {
        continue;
      }

      weeklyGrams += log.pureAlcoholGrams;
      if (log.pureAlcoholGrams > 0) {
        drinkingDayKeys.add('${day.year}-${day.month}-${day.day}');
      }
      if (day == todayStart) {
        todayGrams += log.pureAlcoholGrams;
      }
    }

    final todayStd = AlcoholCalculator.calculateStandardDrinks(
      pureAlcoholGrams: todayGrams,
      standardDrinkGrams: standardDrinkUnitGrams,
    );
    final weeklyStd = AlcoholCalculator.calculateStandardDrinks(
      pureAlcoholGrams: weeklyGrams,
      standardDrinkGrams: standardDrinkUnitGrams,
    );
    final alcoholFreeDays = (7 - drinkingDayKeys.length).clamp(0, 7);

    final dailyExceeded = goal.dailyMaxStandardDrinks != null &&
        todayStd > goal.dailyMaxStandardDrinks!;
    final weeklyExceeded = goal.weeklyMaxStandardDrinks != null &&
        weeklyStd > goal.weeklyMaxStandardDrinks!;
    final alcoholFreeMet =
        alcoholFreeDays >= goal.weeklyAlcoholFreeDaysTarget;

    if (goal.isPaused) {
      return GoalProgressSnapshot(
        goal: goal,
        todayStandardDrinks: todayStd,
        weeklyStandardDrinks: weeklyStd,
        weeklyAlcoholFreeDays: alcoholFreeDays,
        dailyExceeded: dailyExceeded,
        weeklyExceeded: weeklyExceeded,
        alcoholFreeTargetMet: alcoholFreeMet,
        tone: GoalEncouragementTone.paused,
        encouragementTitle: 'Goals gently paused',
        encouragementMessage:
            'Take the space you need. Your logs still stay organized, and you can resume your personal goals anytime.',
      );
    }

    if (dailyExceeded || weeklyExceeded) {
      return GoalProgressSnapshot(
        goal: goal,
        todayStandardDrinks: todayStd,
        weeklyStandardDrinks: weeklyStd,
        weeklyAlcoholFreeDays: alcoholFreeDays,
        dailyExceeded: dailyExceeded,
        weeklyExceeded: weeklyExceeded,
        alcoholFreeTargetMet: alcoholFreeMet,
        tone: GoalEncouragementTone.gentleReflection,
        encouragementTitle: 'One day never defines your progress',
        encouragementMessage:
            'Thank you for logging honestly — awareness is the hardest part. Hydrate, rest well tonight, and treat tomorrow as a fresh start.',
      );
    }

    if (alcoholFreeMet && todayStd == 0) {
      return GoalProgressSnapshot(
        goal: goal,
        todayStandardDrinks: todayStd,
        weeklyStandardDrinks: weeklyStd,
        weeklyAlcoholFreeDays: alcoholFreeDays,
        dailyExceeded: false,
        weeklyExceeded: false,
        alcoholFreeTargetMet: true,
        tone: GoalEncouragementTone.celebrating,
        encouragementTitle: 'Alcohol-free milestone reached',
        encouragementMessage:
            'You have logged $alcoholFreeDays alcohol-free days in the last 7 days — steady habits build up quietly.',
      );
    }

    return GoalProgressSnapshot(
      goal: goal,
      todayStandardDrinks: todayStd,
      weeklyStandardDrinks: weeklyStd,
      weeklyAlcoholFreeDays: alcoholFreeDays,
      dailyExceeded: false,
      weeklyExceeded: false,
      alcoholFreeTargetMet: alcoholFreeMet,
      tone: GoalEncouragementTone.onTrack,
      encouragementTitle: 'Right on your personal pace',
      encouragementMessage:
          'You are staying aligned with the goals you chose for yourself. Every mindful check-in counts.',
    );
  }
}
