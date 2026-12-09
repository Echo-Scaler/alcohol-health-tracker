import 'package:alcohol_health_app/core/database/app_database.dart';
import 'package:alcohol_health_app/features/drink_log/domain/drink_log.dart';
import 'package:flutter/foundation.dart';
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

class _MemoryDrinkLogLocalStore implements DrinkLogLocalStore {
  final Map<String, DrinkLog> _items = {};

  @override
  Future<List<DrinkLog>> fetchActiveLogs() async {
    return _items.values.where((l) => !l.isDeleted).toList()
      ..sort((a, b) => b.consumedAt.compareTo(a.consumedAt));
  }

  @override
  Future<List<DrinkLog>> fetchPendingLogs() async {
    return _items.values.where((l) => l.syncStatus == 'pending').toList()
      ..sort((a, b) => a.updatedAt.compareTo(b.updatedAt));
  }

  @override
  Future<DrinkLog?> findById(String id) async => _items[id];

  @override
  Future<void> upsertLog(DrinkLog log) async {
    _items[log.id] = log;
  }

  @override
  Future<void> markDeleted({
    required String id,
    required DateTime updatedAtUtc,
  }) async {
    final existing = _items[id];
    if (existing != null) {
      _items[id] = existing.copyWith(
        isDeleted: true,
        syncStatus: 'pending',
        updatedAt: updatedAtUtc.toUtc(),
      );
    }
  }
}

final drinkLogLocalStoreProvider = Provider<DrinkLogLocalStore>((ref) {
  if (kIsWeb) {
    return _MemoryDrinkLogLocalStore();
  }
  return SqfliteDrinkLogLocalStore(
    database: ref.watch(appDatabaseProvider),
  );
});
