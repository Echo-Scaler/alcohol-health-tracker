import 'package:alcohol_health_app/core/theme/app_theme.dart';
import 'package:alcohol_health_app/features/drink_catalog/data/drink_catalog_local_store.dart';
import 'package:alcohol_health_app/features/drink_catalog/data/drink_catalog_repository.dart';
import 'package:alcohol_health_app/features/drink_log/presentation/widgets/quick_add_drink_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget buildHarness(InMemoryDrinkCatalogLocalStore store) {
    return ProviderScope(
      overrides: [
        drinkCatalogLocalStoreProvider.overrideWithValue(store),
        drinkCatalogRepositoryProvider.overrideWithValue(
          DrinkCatalogRepository(localStore: store),
        ),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        home: const Scaffold(
          body: QuickAddDrinkSheet(standardDrinkUnitGrams: 10.0),
        ),
      ),
    );
  }

  testWidgets(
      'browse drink database, search brand, toggle favorite, and auto-fill serving size at 360x780',
      (tester) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final store = InMemoryDrinkCatalogLocalStore();
    await tester.pumpWidget(buildHarness(store));
    await tester.pumpAndSettle();

    // Open Drink Database sheet
    await tester.tap(find.byKey(const Key('open_drink_database_button')));
    await tester.pumpAndSettle();

    // Search for Asahi
    await tester.enterText(
      find.byKey(const Key('drink_database_search_field')),
      'Asahi',
    );
    await tester.pumpAndSettle();

    expect(find.text('Asahi Super Dry'), findsOneWidget);

    // Toggle favorite on Asahi Super Dry
    await tester.tap(
      find.byKey(
        const Key('catalog_fav_00000000-0000-4000-8000-000000000101'),
      ),
    );
    await tester.pumpAndSettle();

    // Select 500 ml Can serving size
    await tester.tap(
      find.byKey(
        const Key('serving_00000000-0000-4000-8000-000000000101_500'),
      ),
    );
    await tester.pumpAndSettle();

    // Verify QuickAddDrinkSheet auto-filled name, volume, ABV, and shows Favorites chip
    final nameField = tester.widget<TextFormField>(
      find.byKey(const Key('drink_name_field')),
    );
    final volumeField = tester.widget<TextFormField>(
      find.byKey(const Key('drink_volume_field')),
    );
    final abvField = tester.widget<TextFormField>(
      find.byKey(const Key('drink_abv_field')),
    );

    expect(nameField.controller?.text, 'Asahi Super Dry');
    expect(volumeField.controller?.text, '500');
    expect(abvField.controller?.text, '5.0');
    expect(find.byKey(const Key('quick_add_favorites_header')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'barcode scanner auto-fills known product and shows manual fallback for unknown barcode at 360x780',
      (tester) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final store = InMemoryDrinkCatalogLocalStore();
    await tester.pumpWidget(buildHarness(store));
    await tester.pumpAndSettle();

    // Open Barcode Scanner sheet
    await tester.tap(find.byKey(const Key('open_barcode_scanner_button')));
    await tester.pumpAndSettle();

    // Test unknown barcode -> shows manual entry & save custom fallback
    await tester.enterText(
      find.byKey(const Key('barcode_input_field')),
      '9998887776665',
    );
    await tester.tap(find.byKey(const Key('barcode_lookup_button')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('barcode_not_found_card')), findsOneWidget);
    expect(find.byKey(const Key('barcode_manual_entry_button')), findsOneWidget);
    expect(find.byKey(const Key('barcode_save_custom_button')), findsOneWidget);

    // Test known barcode via sample chip (Dassai 45)
    await tester.tap(find.byKey(const Key('sample_barcode_4936446001501')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('barcode_match_card')), findsOneWidget);
    expect(find.text('Dassai 45 Junmai Daiginjo'), findsOneWidget);

    // Tap Auto-fill button
    final autofillButton = find.byKey(const Key('barcode_autofill_button'));
    await tester.ensureVisible(autofillButton);
    await tester.pumpAndSettle();
    await tester.tap(autofillButton);
    await tester.pumpAndSettle();

    final nameField = tester.widget<TextFormField>(
      find.byKey(const Key('drink_name_field')),
    );
    final volumeField = tester.widget<TextFormField>(
      find.byKey(const Key('drink_volume_field')),
    );
    final abvField = tester.widget<TextFormField>(
      find.byKey(const Key('drink_abv_field')),
    );

    expect(nameField.controller?.text, 'Dassai 45 Junmai Daiginjo');
    expect(volumeField.controller?.text, '180');
    expect(abvField.controller?.text, '16.0');
    expect(tester.takeException(), isNull);
  });
}
