# Phase 21: Drink Database & Barcode / QR Scanner (Pillar B)

## ၁။ ရည်ရွယ်ချက် (Overview)
Phase 21 တွင် Drink Tracking ကို ပိုမိုမြန်ဆန်တိကျစေရန် **Drink Database** (Beer, Wine, Whisky, Sake, Shochu, Cocktail) နှင့် **Barcode / QR Scanner** (Bottle scan -> Auto-fill ABV & volume, မတွေ့ပါက Manual entry သို့မဟုတ် Custom drink အဖြစ် သိမ်းဆည်းခြင်း) ကို Full-Stack Offline-First ပုံစံဖြင့် တည်ဆောက်ခဲ့ပါသည်။

---

## ၂။ Laravel API (`api/`) ပြောင်းလဲမှုများ
- **Migrations**:
  - `api/database/migrations/2026_12_09_060000_create_drink_catalog_items_table.php`: `drink_catalog_items` table (UUID PK, `user_id` nullable for system vs custom drinks, `name`, `brand`, `category`, `default_volume_ml`, `default_unit_label`, `abv_percent`, `barcode` indexed, `serving_presets_json`, soft deletes).
  - `api/database/migrations/2026_12_09_060100_create_user_favorite_drinks_table.php`: `user_favorite_drinks` pivot table with unique `(user_id, drink_catalog_item_id)`.
- **Curated Seeder**:
  - `api/database/seeders/DrinkCatalogSeeder.php`: Beer, Wine, Whisky, Sake, Shochu, Cocktail အမျိုးအစားစုံ 25 မျိုး (Asahi Super Dry, Kirin Ichiban, Heineken, Cabernet Sauvignon, Suntory Kakubin, Yamazaki, Dassai 45, Kuro Kirishima, Highball, Lemon Sour စသည်) ကို realistic ABV, serving presets နှင့် EAN/JAN barcodes များဖြင့် idempotent seed လုပ်ထားပါသည်။
- **Model, Policy, FormRequest, Resource & Controller**:
  - `DrinkCatalogItem`, `DrinkCatalogItemPolicy` (system drinks နှင့် ကိုယ်ပိုင် custom drinks ကိုသာ view/favorite လုပ်နိုင်ပြီး၊ ကိုယ်ပိုင် custom drinks ကိုသာ delete လုပ်နိုင်သည် — `403` owner-scoped)
  - `StoreDrinkCatalogItemRequest`, `DrinkCatalogItemResource`
  - `DrinkCatalogController`:
    - `GET /api/v1/drink-catalog` (`q`, `category`, `min_abv`, `max_abv`, `favorites_only=1`)
    - `POST /api/v1/drink-catalog` (Create custom drink)
    - `DELETE /api/v1/drink-catalog/{drinkCatalogItem}` (Delete own custom drink)
    - `GET /api/v1/drink-catalog/barcode/{barcode}` (Barcode lookup — own custom first, then system catalog; `404` on miss)
    - `POST /api/v1/drink-catalog/{drinkCatalogItem}/favorite` (Toggle favorite)
- **Privacy & Export**:
  - `DataExportController` တွင် `custom_drinks` နှင့် `favorite_drink_ids` ပါဝင်စေပြီး၊ `AuthController::deleteAccount` တွင် အပြီးတိုင် ဖျက်ပေးပါသည်။
- **Drink Categories**:
  - `DrinkLog::CATEGORIES` တွင် `whisky` နှင့် `shochu` ကို ထပ်တိုးထားပါသည်။

---

## ၃။ Flutter App (`app/`) ပြောင်းလဲမှုများ
- **SQLite Schema v6** (`app/lib/core/database/app_database.dart`):
  - `drink_catalog_items` နှင့် `favorite_drink_ids` table များ ထပ်တိုးပြီး `clearHealthTables()` တွင် ပါဝင်စေပါသည်။
- **Drink Catalog Feature** (`app/lib/features/drink_catalog/`):
  - `domain/drink_catalog_item.dart`: `DrinkCatalogItem`, `DrinkServingOption`, `DrinkSelectionResult`
  - `data/default_drink_catalog.dart`: Offline curated dataset (internet မရှိလည်း ချက်ချင်း ရှာဖွေ/scan နိုင်သည်)
  - `data/drink_catalog_local_store.dart`: `SqfliteDrinkCatalogLocalStore` + `InMemoryDrinkCatalogLocalStore` (`kIsWeb` fallback)
  - `data/drink_catalog_repository.dart`: Offline-first search (brand/name/ABV/barcode), category & favorites filter, barcode lookup (local first + API fallback), custom drink CRUD, favorite toggle
  - `presentation/drink_catalog_controller.dart`: Riverpod `AsyncNotifier`
  - `presentation/widgets/drink_database_sheet.dart`: Search bar, Category/Favorites filter chips, 1-tap Favorite heart, Serving Size chips, `+ Custom` button
  - `presentation/widgets/custom_drink_editor_sheet.dart`: Custom drink အသစ်ထည့်ရန် form (missed barcode ကိုပါ auto-fill ပြီး သိမ်းနိုင်သည်)
  - `presentation/widgets/barcode_scanner_sheet.dart`: iOS/Android တွင် `mobile_scanner` live camera scan နှင့် Web/Desktop တွင် graceful manual barcode entry + sample barcode chips fallback; တွေ့လျှင် Auto-fill, မတွေ့လျှင် Manual Entry / Save Custom Drink
- **Quick Add Integration** (`app/lib/features/drink_log/presentation/widgets/quick_add_drink_sheet.dart`):
  - **Database** နှင့် **Scan Bottle** ခလုတ် ၂ ခု + **Favorite Drinks** quick chips ထည့်သွင်း၍ form ထဲသို့ auto-fill လုပ်ပေးပါသည်။

---

## ၄။ စစ်ဆေးအတည်ပြုမှု (Verification)
- **Laravel API**: `docker compose exec -T api php artisan test` -> **61 passed (389 assertions)** (`DrinkCatalogApiTest` အပါအဝင်)
- **Flutter Analyze**: `flutter analyze --fatal-infos` -> **0 issues**
- **Flutter Tests**: `flutter test` -> **65 passed** (`drink_catalog_repository_test.dart`, `drink_database_and_scanner_test.dart` at `360x780` zero-overflow အပါအဝင်)
