import 'package:alcohol_health_app/core/database/app_database.dart';
import 'package:alcohol_health_app/features/drink_log/domain/drink_log.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';

/// Persistence contract for local offline drink logs.
abstract interface class DrinkLogLocalStore {
  Future<List<DrinkLog>> fetchActiveLogs();
  Future<List<DrinkLog>> fetchPendingLogs();
  Future<DrinkLog?> findById(String id);
  Future<void> upsertLog(DrinkLog log);
  Future<void> markDeleted({
    required String id,
    required DateTime updatedAtUtc,
  });
}

class SqfliteDrinkLogLocalStore implements DrinkLogLocalStore {
  SqfliteDrinkLogLocalStore({required this.database});

  final AppDatabase database;

  @override
  Future<List<DrinkLog>> fetchActiveLogs() async {
    final db = await database.open();
    final rows = await db.query(
      'drink_logs',
      where: 'is_deleted = 0',
      orderBy: 'consumed_at DESC, created_at DESC',
    );
    return rows.map(DrinkLog.fromMap).toList();
  }

  @override
  Future<List<DrinkLog>> fetchPendingLogs() async {
    final db = await database.open();
    final rows = await db.query(
      'drink_logs',
      where: "sync_status = 'pending'",
      orderBy: 'updated_at ASC',
    );
    return rows.map(DrinkLog.fromMap).toList();
  }

  @override
  Future<DrinkLog?> findById(String id) async {
    final db = await database.open();
    final rows = await db.query(
      'drink_logs',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) {
      return null;
    }
    return DrinkLog.fromMap(rows.first);
  }

  @override
  Future<void> upsertLog(DrinkLog log) async {
    final db = await database.open();
    await db.insert(
      'drink_logs',
      log.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> markDeleted({
    required String id,
    required DateTime updatedAtUtc,
  }) async {
    final db = await database.open();
    await db.update(
      'drink_logs',
      {
        'is_deleted': 1,
        'sync_status': 'pending',
        'updated_at': updatedAtUtc.toUtc().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}

final drinkLogLocalStoreProvider = Provider<DrinkLogLocalStore>((ref) {
  return SqfliteDrinkLogLocalStore(
    database: ref.watch(appDatabaseProvider),
  );
});
