# Phase 11: Profile, Preferences & Theme Settings (Laravel API + Flutter SQLite v3)

## 1. ရည်ရွယ်ချက် (Objective)
Authenticated user များအနေဖြင့် ကိုယ်ပိုင် **Display Name**, **Timezone**, **Standard Drink Unit (WHO / Country Presets နှင့် Custom 5.0–25.0g)** တို့ကို Server-side validation ဖြင့် ပြင်ဆင်သိမ်းဆည်းနိုင်ရန်နှင့် App **Theme Mode (`System / Light / Dark`)** ကို Offline Local SQLite v3 တွင် သိမ်းဆည်း၍ **Profile** 3rd tab မှ စီမံခန့်ခွဲနိုင်ရန် တည်ဆောက်ခြင်းဖြစ်သည်။

## 2. Hybrid Persistence Architecture
- **Server-Synced Account Preferences (`PATCH /api/v1/auth/preferences`)**:
  - `UpdatePreferencesRequest`: `name` (`1..100`), `timezone` (PHP valid `timezone:all`), `standard_drink_g` (`nullable|numeric|min:5|max:25`) ကို server ဘက်မှ တင်းကျပ်စွာ စစ်ဆေးသည်။
  - `AuthController::updatePreferences`: Authenticated `$request->user()` တစ်ဦးတည်းကိုသာ update လုပ်ပြီး `UserResource` (`effective_standard_drink_g` ပါဝင်) ပြန်ပေးသည်။ `standard_drink_g: null` ပေးပါက WHO default `10.0g` သို့ အလိုအလျောက် ပြန်ပြောင်းသည်။
- **Device-Local Theme Persistence (SQLite v3 `app_preferences`)**:
  - `AppDatabase` version 3 additive migration ဖြင့် `app_preferences (key TEXT PRIMARY KEY, value TEXT NOT NULL)` table ဖန်တီးပြီး `ThemeModeController` မှတစ်ဆင့် `AlcoholHealthApp` (`MaterialApp.router`) တွင် instant offline theme switching ချိတ်ဆက်ထားသည်။

## 3. 2026 Modern Profile & Settings UI
- **3-Tab Navigation (`Home` | `History` | `Profile`)**: `AppNavigationShell` နှင့် `GoRouter` `StatefulShellRoute.indexedStack` တွင် `/profile` branch ထပ်ထည့်ထားသည်။
- **Profile Bento Cards**: Account Hero Card (active standard drink badge), Tracking Preferences Form (WHO/JP `10g`, UK `8g`, US `14g` presets + custom input + timezone dropdown), Appearance Segmented Switcher (`System | Light | Dark`), Offline Sync Diagnostics Card, နှင့် Sign Out။

## 4. Verification Commands
```powershell
# Laravel API
docker compose exec -T api php artisan test

# Flutter App
docker compose --profile tools run --rm flutter sh -c "flutter analyze --fatal-infos && flutter test"
```
