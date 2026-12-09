import 'package:alcohol_health_app/core/database/app_database.dart';
import 'package:alcohol_health_app/features/heart_rate/domain/heart_rate_record.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';

abstract interface class HeartRateLocalStore {
  Future<List<HeartRateRecord>> fetchActiveRecords();
  Future<List<HeartRateRecord>> fetchPendingRecords();
  Future<HeartRateRecord?> findById(String id);
  Future<void> upsertRecord(HeartRateRecord record);
  Future<void> markDeleted({
    required String id,
    required DateTime updatedAtUtc,
  });
}

class SqfliteHeartRateLocalStore implements HeartRateLocalStore {
  SqfliteHeartRateLocalStore({required this.database});

  final AppDatabase database;

  @override
  Future<List<HeartRateRecord>> fetchActiveRecords() async {
    final db = await database.open();
    final rows = await db.query(
      'heart_rate_records',
      where: 'is_deleted = 0',
      orderBy: 'measured_at DESC, created_at DESC',
    );
    return rows.map(HeartRateRecord.fromMap).toList();
  }

  @override
  Future<List<HeartRateRecord>> fetchPendingRecords() async {
    final db = await database.open();
    final rows = await db.query(
      'heart_rate_records',
      where: "sync_status = 'pending'",
      orderBy: 'updated_at ASC',
    );
    return rows.map(HeartRateRecord.fromMap).toList();
  }

  @override
  Future<HeartRateRecord?> findById(String id) async {
    final db = await database.open();
    final rows = await db.query(
      'heart_rate_records',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) {
      return null;
    }
    return HeartRateRecord.fromMap(rows.first);
  }

  @override
  Future<void> upsertRecord(HeartRateRecord record) async {
    final db = await database.open();
    await db.insert(
      'heart_rate_records',
      record.toMap(),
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
      'heart_rate_records',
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

final heartRateLocalStoreProvider = Provider<HeartRateLocalStore>((ref) {
  return SqfliteHeartRateLocalStore(
    database: ref.watch(appDatabaseProvider),
  );
});
