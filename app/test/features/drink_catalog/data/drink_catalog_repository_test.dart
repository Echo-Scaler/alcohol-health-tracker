import 'package:alcohol_health_app/features/drink_catalog/data/drink_catalog_local_store.dart';
import 'package:alcohol_health_app/features/drink_catalog/data/drink_catalog_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DrinkCatalogRepository', () {
    late InMemoryDrinkCatalogLocalStore store;
    late DrinkCatalogRepository repository;

    setUp(() {
      store = InMemoryDrinkCatalogLocalStore();
      repository = DrinkCatalogRepository(localStore: store);
    });

    test('loads curated drinks across Beer, Wine, Whisky, Sake, Shochu, Cocktail',
        () async {
      final items = await repository.getAllItems();
      final categories = items.map((e) => e.category).toSet();

      expect(items.length, greaterThanOrEqualTo(20));
      expect(
        categories,
        containsAll(['beer', 'wine', 'whisky', 'sake', 'shochu', 'cocktail']),
      );
    });

    test('filters by brand name, category, and ABV', () async {
      final items = await repository.getAllItems();

      final asahi = DrinkCatalogRepository.filterItems(items, query: 'Asahi');
      expect(asahi.any((e) => e.name == 'Asahi Super Dry'), isTrue);

      final whiskyOnly =
          DrinkCatalogRepository.filterItems(items, category: 'whisky');
      expect(whiskyOnly, isNotEmpty);
      expect(whiskyOnly.every((e) => e.category == 'whisky'), isTrue);

      final abvMatch = DrinkCatalogRepository.filterItems(items, query: '40.0');
      expect(abvMatch.any((e) => e.name == 'Suntory Kakubin'), isTrue);
    });

    test('looks up seeded and custom barcodes and returns null on miss',
        () async {
      final seeded = await repository.lookupByBarcode('4901004006714');
      expect(seeded, isNotNull);
      expect(seeded!.name, 'Asahi Super Dry');
      expect(seeded.abvPercent, 5.0);

      final miss = await repository.lookupByBarcode('0000000000000');
      expect(miss, isNull);

      final custom = await repository.createCustomDrink(
        name: 'Kyoto Yuzu Ale',
        brand: 'Kyoto Brew',
        category: 'beer',
        defaultVolumeMl: 350,
        defaultUnitLabel: 'can',
        abvPercent: 5.5,
        barcode: '4999111222333',
      );

      final foundCustom = await repository.lookupByBarcode('4999111222333');
      expect(foundCustom, isNotNull);
      expect(foundCustom!.id, custom.id);
      expect(foundCustom.isCustom, isTrue);
      expect(foundCustom.isFavorite, isTrue);
    });

    test('toggles favorite and deletes custom drink', () async {
      const asahiId = '00000000-0000-4000-8000-000000000101';

      final favOn = await repository.toggleFavorite(asahiId);
      expect(favOn, isTrue);

      final itemsAfterFav = await repository.getAllItems();
      final favOnly = DrinkCatalogRepository.filterItems(
        itemsAfterFav,
        favoritesOnly: true,
      );
      expect(favOnly.map((e) => e.id), contains(asahiId));

      final favOff = await repository.toggleFavorite(asahiId);
      expect(favOff, isFalse);

      final custom = await repository.createCustomDrink(
        name: 'Temp Shochu',
        category: 'shochu',
        defaultVolumeMl: 90,
        defaultUnitLabel: 'glass',
        abvPercent: 25.0,
      );
      await repository.deleteCustomDrink(custom.id);

      final remaining = await repository.getAllItems();
      expect(remaining.any((e) => e.id == custom.id), isFalse);
    });
  });
}
