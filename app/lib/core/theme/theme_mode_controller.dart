import 'dart:async';

import 'package:alcohol_health_app/core/database/app_database.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';

abstract class ThemePreferenceStore {
  Future<ThemeMode?> readThemeMode();

  Future<void> saveThemeMode(ThemeMode mode);
}

class SqliteThemePreferenceStore implements ThemePreferenceStore {
  SqliteThemePreferenceStore({required this.database});

  static const String _table = 'app_preferences';
  static const String _themeKey = 'theme_mode';

  final AppDatabase database;

  @override
  Future<ThemeMode?> readThemeMode() async {
    final db = await database.open();
    final rows = await db.query(
      _table,
      columns: ['value'],
      where: 'key = ?',
      whereArgs: [_themeKey],
      limit: 1,
    );
    if (rows.isEmpty) {
      return null;
    }
    final raw = rows.first['value'] as String?;
    return _parseThemeMode(raw);
  }

  @override
  Future<void> saveThemeMode(ThemeMode mode) async {
    final db = await database.open();
    await db.insert(
      _table,
      {'key': _themeKey, 'value': mode.name},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  static ThemeMode? _parseThemeMode(String? raw) {
    switch (raw) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      case 'system':
        return ThemeMode.system;
      default:
        return null;
    }
  }
}

class _MemoryThemePreferenceStore implements ThemePreferenceStore {
  ThemeMode? _mode;

  @override
  Future<ThemeMode?> readThemeMode() async => _mode;

  @override
  Future<void> saveThemeMode(ThemeMode mode) async {
    _mode = mode;
  }
}

final themePreferenceStoreProvider = Provider<ThemePreferenceStore>((ref) {
  if (kIsWeb) {
    return _MemoryThemePreferenceStore();
  }
  return SqliteThemePreferenceStore(
    database: ref.watch(appDatabaseProvider),
  );
});

class ThemeModeController extends Notifier<ThemeMode> {
  bool _hasLoaded = false;

  @override
  ThemeMode build() {
    if (!_hasLoaded) {
      _hasLoaded = true;
      unawaited(Future<void>.microtask(_loadSavedTheme));
    }
    return ThemeMode.system;
  }

  Future<void> _loadSavedTheme() async {
    try {
      final saved = await ref.read(themePreferenceStoreProvider).readThemeMode();
      if (!ref.mounted || saved == null) {
        return;
      }
      state = saved;
    } catch (_) {
      // Fall back safely to ThemeMode.system if local storage is unavailable
      // (for example, in widget tests without sqflite host bindings).
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = mode;
    try {
      await ref.read(themePreferenceStoreProvider).saveThemeMode(mode);
    } catch (_) {
      // Keep the in-memory theme applied even if local persistence fails.
    }
  }
}

final themeModeControllerProvider =
    NotifierProvider<ThemeModeController, ThemeMode>(
  ThemeModeController.new,
);
