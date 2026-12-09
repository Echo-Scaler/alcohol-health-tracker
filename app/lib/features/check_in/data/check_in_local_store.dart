import 'package:alcohol_health_app/core/database/app_database.dart';
import 'package:alcohol_health_app/features/check_in/domain/daily_check_in.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';

abstract interface class CheckInLocalStore {
  Future<List<DailyCheckIn>> fetchActiveCheckIns();
  Future<List<DailyCheckIn>> fetchPendingCheckIns();
  Future<DailyCheckIn?> findById(String id);
  Future<void> upsertCheckIn(DailyCheckIn checkIn);
  Future<void> markDeleted({
    required String id,
    required DateTime updatedAtUtc,
  });
}

class SqfliteCheckInLocalStore implements CheckInLocalStore {
  SqfliteCheckInLocalStore({required this.database});

  final AppDatabase database;

  @override
  Future<List<DailyCheckIn>> fetchActiveCheckIns() async {
    final db = await database.open();
    final rows = await db.query(
      'daily_check_ins',
      where: 'is_deleted = 0',
      orderBy: 'check_in_date DESC, created_at DESC',
    );
    return rows.map(DailyCheckIn.fromMap).toList();
  }

  @override
  Future<List<DailyCheckIn>> fetchPendingCheckIns() async {
    final db = await database.open();
    final rows = await db.query(
      'daily_check_ins',
      where: "sync_status = 'pending'",
      orderBy: 'updated_at ASC',
    );
    return rows.map(DailyCheckIn.fromMap).toList();
  }

  @override
  Future<DailyCheckIn?> findById(String id) async {
    final db = await database.open();
    final rows = await db.query(
      'daily_check_ins',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return DailyCheckIn.fromMap(rows.first);
  }

  @override
  Future<void> upsertCheckIn(DailyCheckIn checkIn) async {
    final db = await database.open();
    await db.insert(
      'daily_check_ins',
      checkIn.toMap(),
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
      'daily_check_ins',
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

class InMemoryCheckInLocalStore implements CheckInLocalStore {
  final Map<String, DailyCheckIn> _items = {};

  @override
  Future<List<DailyCheckIn>> fetchActiveCheckIns() async {
    return _items.values.where((c) => !c.isDeleted).toList()
      ..sort((a, b) => b.checkInDate.compareTo(a.checkInDate));
  }

  @override
  Future<List<DailyCheckIn>> fetchPendingCheckIns() async {
    return _items.values.where((c) => c.syncStatus == 'pending').toList()
      ..sort((a, b) => a.updatedAt.compareTo(b.updatedAt));
  }

  @override
  Future<DailyCheckIn?> findById(String id) async => _items[id];

  @override
  Future<void> upsertCheckIn(DailyCheckIn checkIn) async {
    _items[checkIn.id] = checkIn;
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

final checkInLocalStoreProvider = Provider<CheckInLocalStore>((ref) {
  if (kIsWeb) {
    return InMemoryCheckInLocalStore();
  }
  return SqfliteCheckInLocalStore(
    database: ref.watch(appDatabaseProvider),
  );
});
