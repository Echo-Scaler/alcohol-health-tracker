# Phase 12: Data Export (JSON/CSV) & Account Privacy / Deletion

## 1. ရည်ရွယ်ချက် (Objective)
Apple App Store နှင့် Google Play Store တို့၏ Health & Account App Privacy စည်းမျဉ်းများနှင့် အပြည့်အဝ ကိုက်ညီစေရန် **Personal Data Export (JSON / CSV)** နှင့် **Password-Confirmed Permanent Account Deletion + Full Local Wipe** တို့ကို Laravel API နှင့် Flutter App နှစ်ခုလုံးတွင် တည်ဆောက်ခြင်းဖြစ်သည်။

## 2. Laravel API (`api/`)
- **`GET /api/v1/export` (`DataExportController::show`)**:
  - Authenticated `$request->user()` ၏ ကိုယ်ပိုင် profile (`UserResource`, password/token မပါဝင်), `drink_logs`, `sleep_records`, `heart_rate_records` နှင့် `non_medical_notice` တို့ကို JSON snapshot အဖြစ် ပြန်ပေးသည်။
- **`DELETE /api/v1/auth/account` (`AuthController::deleteAccount`)**:
  - `DeleteAccountRequest` ဖြင့် `current_password` စစ်ဆေးပြီး `Hash::check` မှန်ကန်မှသာ `DB::transaction` အတွင်း user ၏ active/soft-deleted health records အားလုံး (`forceDelete`), Sanctum tokens အားလုံးနှင့် `users` row ကို အပြီးဖျက်သိမ်းသည်။

## 3. Flutter Offline-First Export & Full Local Wipe (`app/`)
- **`HealthDataExporter`**: External package မလိုဘဲ Local SQLite records များမှ structured JSON နှင့် RFC-4180 escaped CSV ကို offline ဖန်တီးပေးသည်။
- **`DataExportSheet`**: `JSON | CSV` segmented switcher, monospace preview နှင့် 1-tap `Copy to Clipboard` ပါဝင်သည်။
- **`DeleteAccountDialog` & `LocalDataClearer`**: `DELETE /auth/account` အောင်မြင်သည်နှင့် `AppDatabase.clearHealthTables()` ဖြင့် device ပေါ်ရှိ Local SQLite health tables + SecureStorage token အားလုံးကို ရှင်းလင်းပြီး `/login` သို့ ပြန်ပို့သည်။

## 4. Verification Commands
```powershell
# Laravel API
docker compose exec -T api php artisan test

# Flutter App
docker compose --profile tools run --rm flutter sh -c "flutter analyze --fatal-infos && flutter test"
```
