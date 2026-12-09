# Phase 23: Smart Reminders, Language Selection (`EN/MY/JA`), Privacy Consent & Biometric App Lock (Pillar D)

## ၁။ ရည်ရွယ်ချက် (Overview)
Phase 23 သည် v2.0 Product Roadmap ၏ နောက်ဆုံး Pillar ဖြစ်ပြီး **Smart Reminder & Notification Settings**, **Language Selection (`EN / MY / JA`)**, **Privacy Consent Log**, နှင့် **Biometric App Lock** တို့ကို Full-Stack Offline-First ပုံစံဖြင့် တည်ဆောက်ပြီးစီးခဲ့ပါသည်။

---

## ၂။ Laravel API (`api/`) ပြောင်းလဲမှုများ
- **Migration** (`api/database/migrations/2026_12_09_080000_add_settings_and_privacy_fields.php`):
  - `users` table: `locale` (`en`, `my`, `ja`), `privacy_consent_version`, `privacy_consent_accepted_at`, `analytics_opt_in` ထပ်တိုးထားပါသည်။
  - `user_reminder_settings` table: `daily_checkin_enabled/time`, `water_reminder_enabled/time`, `sleep_reminder_enabled/time`, `goal_progress_enabled/time` (unique `user_id` FK cascade)။
- **Model, Requests, Resource & Controller**:
  - `UserReminderSetting`, `UpsertReminderSettingsRequest` (`HH:mm` regex validation), `UpdatePrivacyConsentRequest`, `UserReminderSettingResource`, `SettingsController`
  - Endpoints:
    - `GET /api/v1/reminders` & `PUT /api/v1/reminders`
    - `PUT /api/v1/privacy/consent`
    - `PATCH /api/v1/auth/preferences` (`locale` in `en,my,ja`)
- **Export & Account Delete**:
  - `DataExportController` တွင် `reminders` နှင့် `privacy_consent` ပါဝင်စေပြီး `AuthController::deleteAccount` တွင် `UserReminderSetting` ကို အပြီးတိုင် ဖျက်ပေးပါသည်။
- **Feature Tests**: `api/tests/Feature/Api/V1/SettingsAndPrivacyApiTest.php`

---

## ၃။ Flutter App (`app/`) ပြောင်းလဲမှုများ
- **Language Selection (`EN / MY / JA`)**:
  - `app/lib/core/l10n/app_strings.dart` & `locale_controller.dart`: **English**, **မြန်မာ**, **日本語** ကို 1-tap ပြောင်းလဲနိုင်ပြီး restart မလိုဘဲ UI တွင် ချက်ချင်းပြောင်းလဲကာ local + API sync လုပ်ပေးပါသည်။
- **Smart Reminders** (`smart_reminders_card.dart`, `reminder_settings_controller.dart`):
  - Daily Check-in, Water/Hydration, Sleep Tracking, နှင့် Goal Progress reminder ၄ မျိုးလုံးကို Toggle + Custom Time Picker (`showTimePicker`) ဖြင့် သတ်မှတ်နိုင်ပါသည်။
- **Privacy Consent Log** (`privacy_consent_card.dart`, `privacy_consent_controller.dart`):
  - Non-medical personal tracking consent version/timestamp မှတ်တမ်းတင်ခြင်းနှင့် optional anonymous telemetry toggle (health logs ကို မည်သည့်အခါမျှ analytics သို့ မပို့ပါ)။
- **Biometric App Lock** (`local_auth`, `biometric_auth_service.dart`, `biometric_lock_card.dart`, `app_lock_gate.dart`):
  - iOS (Face ID / Touch ID) နှင့် Android (Biometric) တွင် native `local_auth` ဖြင့် လုံခြုံစေပြီး Web/Desktop တွင် graceful fallback unlock ဖြင့် အလုပ်လုပ်ပါသည်။ App resume ဖြစ်ချိန် (သို့) **Lock Now** နှိပ်ချိန်တွင် Editorial Lock Overlay ပြသပါသည်။

---

## ၄။ စစ်ဆေးအတည်ပြုမှု (Verification)
- **Laravel API**: `docker compose exec -T api php artisan test` -> **65 passed (426 assertions)**
- **Flutter Analyze**: `flutter analyze --fatal-infos` -> **0 issues**
- **Flutter Tests**: `flutter test` -> **70 passed** (`settings_reminders_i18n_lock_test.dart` at `360x780` zero-overflow အပါအဝင်)
