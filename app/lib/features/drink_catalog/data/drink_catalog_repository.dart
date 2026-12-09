import 'package:alcohol_health_app/core/network/dio_client.dart';
import 'package:alcohol_health_app/features/drink_catalog/data/default_drink_catalog.dart';
import 'package:alcohol_health_app/features/drink_catalog/data/drink_catalog_local_store.dart';
import 'package:alcohol_health_app/features/drink_catalog/domain/drink_catalog_item.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

class DrinkCatalogRepository {
  DrinkCatalogRepository({
    required this.localStore,
    this.dio,
    Uuid? uuid,
  }) : _uuid = uuid ?? const Uuid();

  final DrinkCatalogLocalStore localStore;
  final Dio? dio;
  final Uuid _uuid;

  Future<List<DrinkCatalogItem>> getAllItems() async {
    final favoriteIds = await localStore.getFavoriteIds();
    final customItems = await localStore.getCustomItems();

    final merged = <String, DrinkCatalogItem>{};
    for (final item in DefaultDrinkCatalog.items) {
      merged[item.id] = item.copyWith(
        isCustom: false,
        isFavorite: favoriteIds.contains(item.id),
      );
    }
    for (final custom in customItems) {
      merged[custom.id] = custom.copyWith(
        isCustom: true,
        isFavorite: favoriteIds.contains(custom.id),
      );
    }

    final list = merged.values.toList()
      ..sort((a, b) {
        if (a.isFavorite != b.isFavorite) {
          return a.isFavorite ? -1 : 1;
        }
        if (a.isCustom != b.isCustom) {
          return a.isCustom ? -1 : 1;
        }
        return a.name.toLowerCase().compareTo(b.name.toLowerCase());
      });

    return list;
  }

  static List<DrinkCatalogItem> filterItems(
    List<DrinkCatalogItem> items, {
    String query = '',
    String category = 'all',
    bool favoritesOnly = false,
  }) {
    final normalizedQuery = query.trim().toLowerCase();
    final numericQuery = double.tryParse(
      normalizedQuery.replaceAll('%', '').trim(),
    );

    return items.where((item) {
      if (favoritesOnly && !item.isFavorite) {
        return false;
      }
      if (category != 'all' && item.category != category) {
        return false;
      }
      if (normalizedQuery.isEmpty) {
        return true;
      }

      final nameMatch = item.name.toLowerCase().contains(normalizedQuery);
      final brandMatch =
          (item.brand ?? '').toLowerCase().contains(normalizedQuery);
      final barcodeMatch =
          (item.barcode ?? '').toLowerCase().contains(normalizedQuery);
      final abvTextMatch =
          item.abvPercent.toStringAsFixed(1).contains(normalizedQuery);
      final abvNumMatch = numericQuery != null &&
          (item.abvPercent - numericQuery).abs() <= 0.5;

      return nameMatch ||
          brandMatch ||
          barcodeMatch ||
          abvTextMatch ||
          abvNumMatch;
    }).toList();
  }

  Future<DrinkCatalogItem?> lookupByBarcode(String rawBarcode) async {
    final barcode = rawBarcode.trim();
    if (barcode.isEmpty) {
      return null;
    }

    final localItems = await getAllItems();
    for (final item in localItems) {
      if (item.barcode != null && item.barcode!.trim() == barcode) {
        return item;
      }
    }

    final client = dio;
    if (client == null) {
      return null;
    }

    try {
      final response = await client.get<Map<String, dynamic>>(
        '/drink-catalog/barcode/${Uri.encodeComponent(barcode)}',
      );
      final data = response.data?['data'];
      if (data is Map<String, dynamic>) {
        return DrinkCatalogItem.fromApiJson(
          data.map((k, v) => MapEntry(k, v as Object?)),
        );
      }
    } on DioException {
      // Offline or 404 — fall back to manual entry gracefully.
    }

    return null;
  }

  Future<DrinkCatalogItem> createCustomDrink({
    required String name,
    required String category,
    required int defaultVolumeMl,
    required String defaultUnitLabel,
    required double abvPercent,
    String? brand,
    String? barcode,
  }) async {
    final trimmedBrand = brand?.trim();
    final trimmedBarcode = barcode?.trim();
    final item = DrinkCatalogItem(
      id: _uuid.v4(),
      name: name.trim(),
      brand: (trimmedBrand == null || trimmedBrand.isEmpty)
          ? null
          : trimmedBrand,
      category: category,
      defaultVolumeMl: defaultVolumeMl,
      defaultUnitLabel: defaultUnitLabel,
      abvPercent: abvPercent,
      barcode: (trimmedBarcode == null || trimmedBarcode.isEmpty)
          ? null
          : trimmedBarcode,
      servingPresets: [
        DrinkServingOption(
          label: '$defaultVolumeMl ml',
          volumeMl: defaultVolumeMl,
          unitLabel: defaultUnitLabel,
        ),
      ],
      isCustom: true,
      isFavorite: true,
    );

    await localStore.upsertCustomItem(item);
    await localStore.toggleFavorite(item.id);

    final client = dio;
    if (client != null) {
      try {
        await client.post<void>(
          '/drink-catalog',
          data: {
            'id': item.id,
            'name': item.name,
            'brand': item.brand,
            'category': item.category,
            'default_volume_ml': item.defaultVolumeMl,
            'default_unit_label': item.defaultUnitLabel,
            'abv_percent': item.abvPercent,
            'barcode': item.barcode,
          },
        );
      } on DioException {
        // Offline-first: custom drink is already saved locally.
      }
    }

    return item;
  }

  Future<void> deleteCustomDrink(String id) async {
    await localStore.deleteCustomItem(id);

    final client = dio;
    if (client != null) {
      try {
        await client.delete<void>('/drink-catalog/$id');
      } on DioException {
        // Offline-first: local delete already applied.
      }
    }
  }

  Future<bool> toggleFavorite(String itemId) async {
    final isFavorite = await localStore.toggleFavorite(itemId);

    final client = dio;
    if (client != null) {
      try {
        await client.post<void>('/drink-catalog/$itemId/favorite');
      } on DioException {
        // Offline-first: local favorite already updated.
      }
    }

    return isFavorite;
  }
}

final drinkCatalogRepositoryProvider = Provider<DrinkCatalogRepository>((ref) {
  return DrinkCatalogRepository(
    localStore: ref.watch(drinkCatalogLocalStoreProvider),
    dio: ref.watch(dioProvider),
  );
});
