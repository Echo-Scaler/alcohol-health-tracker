import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// Local SQLite database helper for offline-first health tracking.
///
/// The Flutter app never connects to MySQL directly; this local database
/// stores records offline and tracks `sync_status` for REST API sync.
class AppDatabase {
  static const String _databaseName = 'alcohol_health_tracker.db';
  static const int _databaseVersion = 1;

  Database? _db;

  Future<Database> open() async {
    final existing = _db;
    if (existing != null && existing.isOpen) {
      return existing;
    }

    final dbPath = p.join(await getDatabasesPath(), _databaseName);
    _db = await openDatabase(
      dbPath,
      version: _databaseVersion,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE drink_logs (
            id TEXT PRIMARY KEY,
            drink_name TEXT NOT NULL,
            category TEXT NOT NULL DEFAULT 'other',
            volume_ml INTEGER NOT NULL,
            abv_percent REAL NOT NULL,
            pure_alcohol_g REAL NOT NULL,
            consumed_at TEXT NOT NULL,
            note TEXT,
            sync_status TEXT NOT NULL DEFAULT 'pending',
            is_deleted INTEGER NOT NULL DEFAULT 0,
            created_at TEXT NOT NULL,
            updated_at TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE INDEX idx_drink_logs_active_consumed
          ON drink_logs (is_deleted, consumed_at DESC)
        ''');
      },
    );

    return _db!;
  }

  Future<void> close() async {
    final existing = _db;
    if (existing != null && existing.isOpen) {
      await existing.close();
      _db = null;
    }
  }
}

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase();
  ref.onDispose(() {
    database.close();
  });
  return database;
});
