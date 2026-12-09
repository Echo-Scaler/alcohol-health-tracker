import 'package:alcohol_health_app/core/database/app_database.dart';
import 'package:alcohol_health_app/features/drink_catalog/domain/drink_catalog_item.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';

abstract class DrinkCatalogLocalStore {
  Future<List<DrinkCatalogItem>> getCustomItems();
  Future<void> upsertCustomItem(DrinkCatalogItem item);
  Future<void> deleteCustomItem(String id);
  Future<Set<String>> getFavoriteIds();
  Future<bool> toggleFavorite(String itemId);
}

class SqfliteDrinkCatalogLocalStore implements DrinkCatalogLocalStore {
  SqfliteDrinkCatalogLocalStore({required this.database});

  final AppDatabase database;

  @override
  Future<List<DrinkCatalogItem>> getCustomItems() async {
    final db = await database.open();
    final favorites = await getFavoriteIds();
    final rows = await db.query(
      'drink_catalog_items',
      orderBy: 'updated_at DESC',
    );
    return rows
        .map(
          (row) => DrinkCatalogItem.fromDbMap(
            row,
            isFavorite: favorites.contains(row['id']),
          ),
        )
        .toList();
  }

  @override
  Future<void> upsertCustomItem(DrinkCatalogItem item) async {
    final db = await database.open();
    await db.insert(
      'drink_catalog_items',
      item.toDbMap(now: DateTime.now()),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> deleteCustomItem(String id) async {
    final db = await database.open();
    await db.transaction((txn) async {
      await txn.delete(
        'drink_catalog_items',
        where: 'id = ?',
        whereArgs: [id],
      );
      await txn.delete(
        'favorite_drink_ids',
        where: 'drink_catalog_item_id = ?',
        whereArgs: [id],
      );
    });
  }

  @override
  Future<Set<String>> getFavoriteIds() async {
    final db = await database.open();
    final rows = await db.query('favorite_drink_ids');
    return rows.map((row) => row['drink_catalog_item_id']! as String).toSet();
  }

  @override
  Future<bool> toggleFavorite(String itemId) async {
    final db = await database.open();
    final existing = await db.query(
      'favorite_drink_ids',
      where: 'drink_catalog_item_id = ?',
      whereArgs: [itemId],
      limit: 1,
    );
    if (existing.isNotEmpty) {
      await db.delete(
        'favorite_drink_ids',
        where: 'drink_catalog_item_id = ?',
        whereArgs: [itemId],
      );
      return false;
    }

    await db.insert(
      'favorite_drink_ids',
      {
        'drink_catalog_item_id': itemId,
        'created_at': DateTime.now().toUtc().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    return true;
  }
}

class InMemoryDrinkCatalogLocalStore implements DrinkCatalogLocalStore {
  final Map<String, DrinkCatalogItem> _customItems = {};
  final Set<String> _favoriteIds = {};

  @override
  Future<List<DrinkCatalogItem>> getCustomItems() async {
    return _customItems.values
        .map((item) => item.copyWith(isFavorite: _favoriteIds.contains(item.id)))
        .toList();
  }

  @override
  Future<void> upsertCustomItem(DrinkCatalogItem item) async {
    _customItems[item.id] = item;
  }

  @override
  Future<void> deleteCustomItem(String id) async {
    _customItems.remove(id);
    _favoriteIds.remove(id);
  }

  @override
  Future<Set<String>> getFavoriteIds() async {
    return Set<String>.from(_favoriteIds);
  }

  @override
  Future<bool> toggleFavorite(String itemId) async {
    if (_favoriteIds.contains(itemId)) {
      _favoriteIds.remove(itemId);
      return false;
    }
    _favoriteIds.add(itemId);
    return true;
  }
}

final drinkCatalogLocalStoreProvider = Provider<DrinkCatalogLocalStore>((ref) {
  if (kIsWeb) {
    return InMemoryDrinkCatalogLocalStore();
  }
  return SqfliteDrinkCatalogLocalStore(
    database: ref.watch(appDatabaseProvider),
  );
});
