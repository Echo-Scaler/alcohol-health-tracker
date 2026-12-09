import 'package:alcohol_health_app/core/database/app_database.dart';
import 'package:alcohol_health_app/features/sleep/domain/sleep_record.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';

abstract interface class SleepLocalStore {
  Future<List<SleepRecord>> fetchActiveRecords();
  Future<List<SleepRecord>> fetchPendingRecords();
  Future<SleepRecord?> findById(String id);
  Future<void> upsertRecord(SleepRecord record);
  Future<void> markDeleted({
    required String id,
    required DateTime updatedAtUtc,
  });
}

class SqfliteSleepLocalStore implements SleepLocalStore {
  SqfliteSleepLocalStore({required this.database});

  final AppDatabase database;

  @override
  Future<List<SleepRecord>> fetchActiveRecords() async {
    final db = await database.open();
    final rows = await db.query(
      'sleep_records',
      where: 'is_deleted = 0',
      orderBy: 'sleep_start_at DESC, created_at DESC',
    );
    return rows.map(SleepRecord.fromMap).toList();
  }

  @override
  Future<List<SleepRecord>> fetchPendingRecords() async {
    final db = await database.open();
    final rows = await db.query(
      'sleep_records',
      where: "sync_status = 'pending'",
      orderBy: 'updated_at ASC',
    );
    return rows.map(SleepRecord.fromMap).toList();
  }

  @override
  Future<SleepRecord?> findById(String id) async {
    final db = await database.open();
    final rows = await db.query(
      'sleep_records',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) {
      return null;
    }
    return SleepRecord.fromMap(rows.first);
  }

  @override
  Future<void> upsertRecord(SleepRecord record) async {
    final db = await database.open();
    await db.insert(
      'sleep_records',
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
      'sleep_records',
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

class _MemorySleepLocalStore implements SleepLocalStore {
  final Map<String, SleepRecord> _items = {};

  @override
  Future<List<SleepRecord>> fetchActiveRecords() async {
    return _items.values.where((r) => !r.isDeleted).toList()
      ..sort((a, b) => b.sleepStartAt.compareTo(a.sleepStartAt));
  }

  @override
  Future<List<SleepRecord>> fetchPendingRecords() async {
    return _items.values.where((r) => r.syncStatus == 'pending').toList()
      ..sort((a, b) => a.updatedAt.compareTo(b.updatedAt));
  }

  @override
  Future<SleepRecord?> findById(String id) async => _items[id];

  @override
  Future<void> upsertRecord(SleepRecord record) async {
    _items[record.id] = record;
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

final sleepLocalStoreProvider = Provider<SleepLocalStore>((ref) {
  if (kIsWeb) {
    return _MemorySleepLocalStore();
  }
  return SqfliteSleepLocalStore(
    database: ref.watch(appDatabaseProvider),
  );
});
