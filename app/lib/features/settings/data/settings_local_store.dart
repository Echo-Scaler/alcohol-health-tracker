import 'package:alcohol_health_app/core/database/app_database.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';

abstract class SettingsLocalStore {
  Future<String?> readString(String key);
  Future<void> writeString(String key, String value);
}

class SqfliteSettingsLocalStore implements SettingsLocalStore {
  SqfliteSettingsLocalStore({required this.database});

  final AppDatabase database;

  @override
  Future<String?> readString(String key) async {
    final db = await database.open();
    final rows = await db.query(
      'app_preferences',
      where: 'key = ?',
      whereArgs: [key],
      limit: 1,
    );
    if (rows.isEmpty) {
      return null;
    }
    return rows.first['value'] as String?;
  }

  @override
  Future<void> writeString(String key, String value) async {
    final db = await database.open();
    await db.insert(
      'app_preferences',
      {'key': key, 'value': value},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
}

class InMemorySettingsLocalStore implements SettingsLocalStore {
  final Map<String, String> _values = {};

  @override
  Future<String?> readString(String key) async => _values[key];

  @override
  Future<void> writeString(String key, String value) async {
    _values[key] = value;
  }
}

final settingsLocalStoreProvider = Provider<SettingsLocalStore>((ref) {
  if (kIsWeb) {
    return InMemorySettingsLocalStore();
  }
  return SqfliteSettingsLocalStore(
    database: ref.watch(appDatabaseProvider),
  );
});
