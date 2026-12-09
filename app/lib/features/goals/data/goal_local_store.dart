import 'package:alcohol_health_app/core/database/app_database.dart';
import 'package:alcohol_health_app/features/goals/domain/user_goal.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';

abstract interface class GoalLocalStore {
  Future<UserGoal?> fetchGoal();
  Future<void> upsertGoal(UserGoal goal);
}

class SqfliteGoalLocalStore implements GoalLocalStore {
  SqfliteGoalLocalStore({required this.database});

  final AppDatabase database;

  @override
  Future<UserGoal?> fetchGoal() async {
    final db = await database.open();
    final rows = await db.query(
      'user_goals',
      where: 'id = ?',
      whereArgs: const ['current'],
      limit: 1,
    );
    if (rows.isEmpty) {
      return null;
    }
    return UserGoal.fromMap(rows.first);
  }

  @override
  Future<void> upsertGoal(UserGoal goal) async {
    final db = await database.open();
    await db.insert(
      'user_goals',
      goal.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
}

class InMemoryGoalLocalStore implements GoalLocalStore {
  UserGoal? _goal;

  @override
  Future<UserGoal?> fetchGoal() async => _goal;

  @override
  Future<void> upsertGoal(UserGoal goal) async {
    _goal = goal;
  }
}

final goalLocalStoreProvider = Provider<GoalLocalStore>((ref) {
  if (kIsWeb) {
    return InMemoryGoalLocalStore();
  }
  return SqfliteGoalLocalStore(
    database: ref.watch(appDatabaseProvider),
  );
});
