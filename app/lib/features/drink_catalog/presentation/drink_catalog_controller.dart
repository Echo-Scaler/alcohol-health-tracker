import 'package:alcohol_health_app/features/drink_catalog/data/drink_catalog_repository.dart';
import 'package:alcohol_health_app/features/drink_catalog/domain/drink_catalog_item.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DrinkCatalogController extends AsyncNotifier<List<DrinkCatalogItem>> {
  @override
  Future<List<DrinkCatalogItem>> build() {
    return ref.watch(drinkCatalogRepositoryProvider).getAllItems();
  }

  Future<void> refresh() async {
    state = AsyncData(
      await ref.read(drinkCatalogRepositoryProvider).getAllItems(),
    );
  }

  Future<bool> toggleFavorite(String itemId) async {
    final isFav =
        await ref.read(drinkCatalogRepositoryProvider).toggleFavorite(itemId);
    await refresh();
    return isFav;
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
    final created =
        await ref.read(drinkCatalogRepositoryProvider).createCustomDrink(
              name: name,
              category: category,
              defaultVolumeMl: defaultVolumeMl,
              defaultUnitLabel: defaultUnitLabel,
              abvPercent: abvPercent,
              brand: brand,
              barcode: barcode,
            );
    await refresh();
    return created;
  }

  Future<void> deleteCustomDrink(String id) async {
    await ref.read(drinkCatalogRepositoryProvider).deleteCustomDrink(id);
    await refresh();
  }

  Future<DrinkCatalogItem?> lookupByBarcode(String barcode) {
    return ref.read(drinkCatalogRepositoryProvider).lookupByBarcode(barcode);
  }
}

final drinkCatalogControllerProvider =
    AsyncNotifierProvider<DrinkCatalogController, List<DrinkCatalogItem>>(
  DrinkCatalogController.new,
);
