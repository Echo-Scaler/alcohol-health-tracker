# Phase 06: Flutter Drink Log Feature (Local SQLite Offline-First & Quick-Add UI)

## 1. ရည်ရွယ်ချက် (Objective)
Flutter App (`app/`) တွင် အင်တာနက်မရှိချိန်၌ပင် `< 100ms` အတွင်း သောက်သုံးမှုမှတ်တမ်းများကို သိမ်းဆည်း/ပြင်ဆင်/ဖျက်နိုင်မည့် **Offline-First Local SQLite CRUD** နှင့် **3-Tap Quick-Add Bottom Sheet UI** ကို တည်ဆောက်ပြီး Home Dashboard နှင့် တိုက်ရိုက်ချိတ်ဆက်ခြင်းဖြစ်သည်။

## 2. Offline-First SQLite Architecture
- **Local Database (`app_database.dart`)**: `sqflite` ဖြင့် `alcohol_health_tracker.db` တွင် `drink_logs` table (UUID v4 primary key, `pure_alcohol_g`, `consumed_at` UTC, `sync_status = 'pending'`, `is_deleted = 0/1`, composite index `(is_deleted, consumed_at DESC)`) ကို ဖန်တီးထားသည်။
- **Testable Local Store (`drink_log_local_store.dart`)**: `DrinkLogLocalStore` interface နှင့် `SqfliteDrinkLogLocalStore` ကို ခွဲထုတ်ထားသဖြင့် unit/widget test များကို `InMemoryDrinkLogLocalStore` ဖြင့် လျင်မြန်တိကျစွာ run နိုင်သည်။
- **Local-Timezone Daily Grouping**: Database တွင် UTC ဖြင့်သိမ်းပြီး နေ့စဉ်စုစုပေါင်းနှင့် 7-day trend တွက်ချိန်တွင် User ၏ Local calendar day ဖြင့်သာ group လုပ်သည်။
- **Sync Readiness**: Record အသစ်/ပြင်/ဖျက် တိုင်း `sync_status = 'pending'` နှင့် `updated_at` (UTC) မှတ်သားထားသဖြင့် Phase 09 Offline Sync Engine နှင့် တိုက်ရိုက်ချိတ်ဆက်နိုင်သည်။

## 3. 3-Tap Quick-Add UI (`quick_add_drink_sheet.dart`)
1. Home Dashboard မှ `+ Log Drink` နှိပ်သည်
2. Quick Preset chip (`Beer 350ml · 5%`, `Draft 500ml · 5%`, `Wine 150ml · 12%`, `Highball 350ml · 7%`, `Sake 180ml · 15%`) နှိပ်သည် -> Live Pure Alcohol Preview (`g` + WHO standard drinks, `tabular-nums`) ချက်ချင်းပြောင်းသည်
3. `Save Drink` နှိပ်သည် -> Home Dashboard ချက်ချင်း update!
- Saved drink item ကို နှိပ်၍ Edit နှင့် Soft-Delete လုပ်နိုင်သည်။

## 4. ပြင်ဆင်/ဖန်တီးခဲ့သော ဖိုင်များ (`app/` နှင့် `docs/` သီးသန့်)
- `app/lib/core/database/app_database.dart` — SQLite schema & index
- `app/lib/features/drink_log/domain/drink_log.dart` — `DrinkLog`, `DrinkPreset`, `DrinkCategories`
- `app/lib/features/drink_log/data/drink_log_local_store.dart` — `DrinkLogLocalStore` & `SqfliteDrinkLogLocalStore`
- `app/lib/features/drink_log/data/drink_log_repository.dart` — Offline-first CRUD + local-day aggregation
- `app/lib/features/drink_log/presentation/drink_log_controller.dart` — Riverpod `AsyncNotifier<List<DrinkLog>>`
- `app/lib/features/drink_log/presentation/widgets/quick_add_drink_sheet.dart` — 3-Tap Add/Edit/Delete modal bottom sheet
- `app/lib/features/home/presentation/home_dashboard_screen.dart` & `today_drink_list_section.dart` — Live local SQLite wiring
- `app/test/helpers/drink_log_test_fakes.dart`, `app/test/features/drink_log/data/drink_log_repository_test.dart`, `app/test/features/drink_log/presentation/quick_add_drink_flow_test.dart`, `app/test/features/home/presentation/home_dashboard_screen_test.dart`, `app/test/features/auth/presentation/auth_flow_widget_test.dart`

## 5. Verification Commands
```powershell
docker compose --profile tools run --rm flutter flutter analyze --fatal-infos
docker compose --profile tools run --rm flutter flutter test
```
