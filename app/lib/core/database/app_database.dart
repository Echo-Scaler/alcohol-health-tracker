import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// Local SQLite database helper for offline-first health tracking.
///
/// The Flutter app never connects to MySQL directly; this local database
/// stores records offline and tracks `sync_status` for REST API sync.
class AppDatabase {
  static const String _databaseName = 'alcohol_health_tracker.db';
  static const int _databaseVersion = 7;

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
        await _createDrinkLogsTable(db);
        await _createSleepRecordsTable(db);
        await _createHeartRateRecordsTable(db);
        await _createAppPreferencesTable(db);
        await _createUserGoalsTable(db);
        await _createDailyCheckInsTable(db);
        await _createDrinkCatalogTables(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await _createSleepRecordsTable(db);
          await _createHeartRateRecordsTable(db);
        }
        if (oldVersion < 3) {
          await _createAppPreferencesTable(db);
        }
        if (oldVersion < 4) {
          await db.execute(
            'ALTER TABLE drink_logs ADD COLUMN quantity INTEGER NOT NULL DEFAULT 1',
          );
          await db.execute(
            "ALTER TABLE drink_logs ADD COLUMN unit_label TEXT NOT NULL DEFAULT 'serving'",
          );
        }
        if (oldVersion < 5) {
          await _createUserGoalsTable(db);
          await _createDailyCheckInsTable(db);
        }
        if (oldVersion < 6) {
          await _createDrinkCatalogTables(db);
        }
        if (oldVersion < 7) {
          await db.execute(
            'ALTER TABLE drink_logs ADD COLUMN cost_amount REAL',
          );
          await db.execute(
            "ALTER TABLE user_goals ADD COLUMN currency_code TEXT NOT NULL DEFAULT 'JPY'",
          );
          await db.execute(
            'ALTER TABLE user_goals ADD COLUMN avg_spend_per_drinking_day REAL',
          );
          await db.execute(
            'ALTER TABLE user_goals ADD COLUMN monthly_savings_goal REAL',
          );
        }
      },
    );

    return _db!;
  }

  Future<void> _createDrinkLogsTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS drink_logs (
        id TEXT PRIMARY KEY,
        drink_name TEXT NOT NULL,
        category TEXT NOT NULL DEFAULT 'other',
        volume_ml INTEGER NOT NULL,
        quantity INTEGER NOT NULL DEFAULT 1,
        unit_label TEXT NOT NULL DEFAULT 'serving',
        abv_percent REAL NOT NULL,
        pure_alcohol_g REAL NOT NULL,
        cost_amount REAL,
        consumed_at TEXT NOT NULL,
        note TEXT,
        sync_status TEXT NOT NULL DEFAULT 'pending',
        is_deleted INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_drink_logs_active_consumed
      ON drink_logs (is_deleted, consumed_at DESC)
    ''');
  }

  Future<void> _createSleepRecordsTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS sleep_records (
        id TEXT PRIMARY KEY,
        sleep_start_at TEXT NOT NULL,
        sleep_end_at TEXT NOT NULL,
        duration_minutes INTEGER NOT NULL,
        quality_rating INTEGER,
        note TEXT,
        sync_status TEXT NOT NULL DEFAULT 'pending',
        is_deleted INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_sleep_records_active_start
      ON sleep_records (is_deleted, sleep_start_at DESC)
    ''');
  }

  Future<void> _createHeartRateRecordsTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS heart_rate_records (
        id TEXT PRIMARY KEY,
        bpm INTEGER NOT NULL,
        context TEXT NOT NULL DEFAULT 'resting',
        measured_at TEXT NOT NULL,
        note TEXT,
        sync_status TEXT NOT NULL DEFAULT 'pending',
        is_deleted INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_heart_rate_records_active_measured
      ON heart_rate_records (is_deleted, measured_at DESC)
    ''');
  }

  Future<void> _createAppPreferencesTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS app_preferences (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');
  }

  Future<void> _createUserGoalsTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS user_goals (
        id TEXT PRIMARY KEY,
        daily_max_standard_drinks REAL,
        weekly_max_standard_drinks REAL,
        weekly_alcohol_free_days_target INTEGER NOT NULL DEFAULT 2,
        is_paused INTEGER NOT NULL DEFAULT 0,
        paused_at TEXT,
        currency_code TEXT NOT NULL DEFAULT 'JPY',
        avg_spend_per_drinking_day REAL,
        monthly_savings_goal REAL,
        sync_status TEXT NOT NULL DEFAULT 'pending',
        updated_at TEXT NOT NULL
      )
    ''');
  }

  Future<void> _createDailyCheckInsTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS daily_check_ins (
        id TEXT PRIMARY KEY,
        check_in_date TEXT NOT NULL,
        mood INTEGER NOT NULL,
        stress_level INTEGER NOT NULL,
        energy_level INTEGER NOT NULL,
        anxiety_level INTEGER NOT NULL,
        is_alcohol_free_day INTEGER NOT NULL DEFAULT 0,
        note TEXT,
        sync_status TEXT NOT NULL DEFAULT 'pending',
        is_deleted INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_daily_check_ins_active_date
      ON daily_check_ins (is_deleted, check_in_date DESC)
    ''');
  }

  Future<void> _createDrinkCatalogTables(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS drink_catalog_items (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        brand TEXT,
        category TEXT NOT NULL DEFAULT 'other',
        default_volume_ml INTEGER NOT NULL,
        default_unit_label TEXT NOT NULL DEFAULT 'serving',
        abv_percent REAL NOT NULL,
        barcode TEXT,
        serving_presets_json TEXT,
        is_custom INTEGER NOT NULL DEFAULT 1,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_drink_catalog_barcode
      ON drink_catalog_items (barcode)
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS favorite_drink_ids (
        drink_catalog_item_id TEXT PRIMARY KEY,
        created_at TEXT NOT NULL
      )
    ''');
  }

  Future<void> clearHealthTables() async {
    final db = await open();
    await db.transaction((txn) async {
      await txn.delete('drink_logs');
      await txn.delete('sleep_records');
      await txn.delete('heart_rate_records');
      await txn.delete('user_goals');
      await txn.delete('daily_check_ins');
      await txn.delete('drink_catalog_items');
      await txn.delete('favorite_drink_ids');
    });
  }

  Future<void> close() async {
    final existing = _db;
    if (existing != null && existing.isOpen) {
      await existing.close();
      _db = null;
    }
  }
}

abstract class LocalDataClearer {
  Future<void> clearAllHealthData();
}

class SqliteLocalDataClearer implements LocalDataClearer {
  SqliteLocalDataClearer({required this.database});

  final AppDatabase database;

  @override
  Future<void> clearAllHealthData() {
    return database.clearHealthTables();
  }
}

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase();
  ref.onDispose(() {
    database.close();
  });
  return database;
});

class _NoOpLocalDataClearer implements LocalDataClearer {
  @override
  Future<void> clearAllHealthData() async {}
}

final localDataClearerProvider = Provider<LocalDataClearer>((ref) {
  if (kIsWeb) {
    return _NoOpLocalDataClearer();
  }
  return SqliteLocalDataClearer(
    database: ref.watch(appDatabaseProvider),
  );
});
