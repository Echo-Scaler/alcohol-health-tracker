# Alcohol & Health Tracking App — Project Structure & Step-by-Step Implementation Guide (Burmese)

ဤစာတမ်းသည် **Alcohol & Health Tracking App (iOS & Android — Flutter + Laravel + MySQL + Docker)** ၏ Monorepo ဖိုဒါဖွဲ့စည်းပုံ (Project Structure) နှင့် Phase တစ်ခုချင်းစီ အကောင်အထည်ဖော်မည့် အဆင့်အသေးစိတ် (Step-by-Step Guide) ကို ရှင်းလင်းစွာ မှတ်တမ်းတင်ထားခြင်း ဖြစ်ပါသည်။

---

## 1. Monorepo Project Structure (စီမံကိန်း ဖိုဒါဖွဲ့စည်းပုံ)

```text
alcohol-health/
├── .agents/
│   └── rules/
│       └── git-workflow-rule.md        # Industry-standard Git branching & commit စည်းမျဉ်း
├── .github/
│   └── workflows/
│       └── ci.yml                      # GitHub Actions CI/CD (Flutter + Laravel automated tests)
├── .env.example                        # Docker & DB environment template (Secrets မထည့်ရ)
├── .gitignore                          # .env, vendor/, build/ စသည်တို့ကို git မှ ဖယ်ထုတ်ရန်
├── AGENTS.md                           # Project-wide AI & Engineering rules
├── docker-compose.yml                  # mysql (8.0), api (PHP 8.3), flutter (stable) services
│
├── docker/
│   ├── api/
│   │   └── Dockerfile                  # PHP 8.3 + Composer + pdo_mysql, bcmath, mbstring, zip
│   └── flutter/
│       └── Dockerfile                  # Flutter Stable CLI container (analyze & test အတွက်)
│
├── app/                                # Flutter Mobile App (iOS & Android)
│   ├── lib/
│   │   ├── main.dart                   # App entry point + ProviderScope
│   │   ├── app.dart                    # MaterialApp.router + Light/Dark Theme
│   │   ├── core/
│   │   │   ├── config/
│   │   │   │   ├── app_env.dart        # --dart-define မှ API_BASE_URL ဖတ်ရန်
│   │   │   │   └── health_constants.dart # WHO Standard Drink = 10.0g, Ethanol Density = 0.789
│   │   │   ├── database/               # Local SQLite (sqflite) schema & migration helper
│   │   │   ├── network/                # Dio client, Sanctum Auth & Error interceptors
│   │   │   ├── router/                 # GoRouter routes & Auth redirect guards
│   │   │   ├── storage/                # flutter_secure_storage (Sanctum token သီးသန့်)
│   │   │   ├── theme/                  # Calm Wellness 60-30-10 Design Tokens & tabular-nums
│   │   │   ├── utils/                  # Pure alcohol calculator & date/timezone formatters
│   │   │   └── widgets/                # Reusable cards, shimmers, empty/error states
│   │   └── features/
│   │       ├── auth/                   # Login / Register (data, domain, presentation)
│   │       ├── home/                   # Home Dashboard UI & daily summary providers
│   │       ├── drink_log/              # Quick-Add Bottom Sheet, presets, SQLite + API CRUD
│   │       ├── sleep/                  # Sleep records UI & repository
│   │       ├── heart_rate/             # Heart rate records UI & repository
│   │       └── sync/                   # Offline-first Push/Pull Sync queue engine
│   └── test/                           # Unit tests & Widget tests
│
├── api/                                # Laravel 11 REST API (PHP + Sanctum + MySQL)
│   ├── app/
│   │   ├── Http/
│   │   │   ├── Controllers/Api/V1/     # Thin Controllers (Auth, DrinkLog, Sleep, HeartRate)
│   │   │   ├── Requests/V1/            # FormRequest input validation classes
│   │   │   └── Resources/V1/           # Consistent JSON API response formatting
│   │   ├── Models/                     # User, DrinkLog, SleepRecord, HeartRateRecord
│   │   ├── Policies/                   # User ownership authorization (IDOR ကာကွယ်ရန်)
│   │   └── Services/                   # AlcoholCalculatorService (Server-side တွက်ချက်မှု)
│   ├── config/
│   │   └── health.php                  # Configurable WHO standard_drink_grams (10.0g)
│   ├── database/
│   │   ├── factories/                  # Test data factories
│   │   └── migrations/                 # UUID PK, Soft Deletes, Composite Indexes
│   ├── routes/
│   │   └── api.php                     # /api/v1/* versioned routes
│   └── tests/
│       ├── Unit/                       # Pure alcohol calculation unit tests
│       └── Feature/Api/V1/             # Auth, Policy, Validation, CRUD feature tests
│
└── docs/                               # Burmese Markdown Documentation (Phase အလိုက်)
    ├── project-structure.md            # ယခုစာတမ်း (Structure & Roadmap overview)
    ├── phase-01-project-setup.md
    ├── phase-02-auth-api.md
    ├── phase-03-flutter-auth.md
    ├── phase-04-home-dashboard.md
    ├── phase-05-drink-log-api.md
    ├── phase-06-flutter-drink-log.md
    ├── phase-07-sleep-heart-rate-api.md
    ├── phase-08-flutter-sleep-hr.md
    └── phase-09-offline-sync.md
```

---

## 2. Folder တစ်ခုချင်းစီ၏ တာဝန် (Purpose of Each Layer)

- **`app/` (Flutter)**: iOS နှင့် Android UI/UX အားလုံးကို တာဝန်ယူသည်။ **MySQL နှင့် တိုက်ရိုက် လုံးဝ မချိတ်ဆက်ရပါ**။ Local SQLite နှင့် Laravel REST API (Dio) မှတစ်ဆင့်သာ ဒေတာဖလှယ်သည်။
- **`api/` (Laravel)**: Business logic, Input validation (`FormRequest`), User authorization (`Policy`), Sanctum authentication နှင့် Server-side `pure_alcohol_g` တွက်ချက်မှုအားလုံး၏ Single Source of Truth ဖြစ်သည်။
- **`docker/` & `docker-compose.yml`**: Local developer စက်တိုင်းနှင့် CI/CD တွင် PHP 8.3, MySQL 8.0 (`InnoDB`, `utf8mb4`), Flutter Stable တို့ကို တစ်ပြေးညီ run/test လုပ်နိုင်စေသည်။
- **`docs/`**: Phase တစ်ခုချင်းစီပြီးတိုင်း မြန်မာဘာသာဖြင့် ပြုလုပ်ခဲ့သော အပြောင်းအလဲများ၊ API contracts နှင့် စမ်းသပ်နည်းများကို မှတ်တမ်းတင်သည်။
- **`.agents/rules/` & `AGENTS.md`**: Feature/Fix တိုင်းအတွက် Industry-standard Git branching နှင့် clean commit history စည်းမျဉ်းများကို အလိုအလျောက် လိုက်နာစေသည်။

---

## 3. Step-by-Step Implementation Guide (အဆင့်တစ်ခုချင်းစီ အသေးစိတ်)

အဆင့်တိုင်းတွင် **Dedicated Git Branch** ဖန်တီးခြင်း -> Plan အတည်ပြုခြင်း -> Implementation -> Tests (`flutter analyze`, `flutter test`, `php artisan test`) -> Burmese Doc ရေးခြင်း -> Japanese Commit Message ဖြင့် Commit လုပ်ခြင်း (Approval မရဘဲ Push မလုပ်ခြင်း) ဟူသော Workflow ကို အတိအကျ လိုက်နာပါမည်။

### Phase 01: Monorepo, Docker Environment & Health Calculation Foundation
- **Branch**: `chore/phase-01-project-setup`
- **လုပ်ဆောင်မည့်အချက်များ**:
  1. Git init (`main`) နှင့် remote (`Echo-Scaler/alcohol-health-tracker`) ချိတ်ဆက်ခြင်း။
  2. `docker-compose.yml` (`mysql:8.0`, `api`, `flutter`) နှင့် `.env.example`, `.gitignore` တည်ဆောက်ခြင်း။
  3. Laravel 11 + Sanctum ကို `api/` တွင် တည်ဆောက်ပြီး `config/health.php` (WHO `10.0g`, ethanol density `0.789`) နှင့် `AlcoholCalculatorService` ရေးသားခြင်း။
  4. Flutter project ကို `app/` တွင် တည်ဆောက်ပြီး Riverpod, GoRouter, Dio, SQLite, Secure Storage dependencies ထည့်သွင်းခြင်း၊ `app_theme.dart` နှင့် `alcohol_calculator.dart` ရေးသားခြင်း။
  5. Pure Alcohol Formula (`volume_ml * abv_percent / 100 * 0.789`) အတွက် Unit Tests များကို Laravel နှင့် Flutter နှစ်ဖက်လုံးတွင် စစ်ဆေးအောင်မြင်စေခြင်း။
- **Doc**: `docs/phase-01-project-setup.md`

### Phase 02: Laravel Sanctum Authentication API
- **Branch**: `feat/auth-api`
- **လုပ်ဆောင်မည့်အချက်များ**:
  1. `users` migration တွင် `timezone` နှင့် `standard_drink_g` (optional override) ထည့်သွင်းခြင်း။
  2. `/api/v1/auth/register`, `/api/v1/auth/login`, `/api/v1/auth/logout`, `/api/v1/auth/me` endpoints များ တည်ဆောက်ခြင်း။
  3. `FormRequest` validation နှင့် Sanctum personal access token ထုတ်ပေး/ဖျက်သိမ်းခြင်း။
  4. Feature tests: register, login success/fail, token revoke, unauthenticated `401` စစ်ဆေးခြင်း။
- **Doc**: `docs/phase-02-auth-api.md`

### Phase 03: Flutter Auth Flow & Secure Networking
- **Branch**: `feat/flutter-auth`
- **လုပ်ဆောင်မည့်အချက်များ**:
  1. `flutter_secure_storage` wrapper (Token ကို Keychain / Keystore ထဲတွင်သာ သိမ်းရန်)။
  2. Dio HTTP client + Auth Bearer interceptor + `401` auto-logout handler။
  3. Riverpod AuthNotifier + GoRouter authentication redirect guard။
  4. Modern Login & Register UI screens (Loading, Error, Validation states အပြည့်အစုံ)။
- **Doc**: `docs/phase-03-flutter-auth.md`

### Phase 04: Flutter Home Dashboard UI (Sample Data Only)
- **Branch**: `feat/home-dashboard-ui`
- **လုပ်ဆောင်မည့်အချက်များ**:
  1. Calm Wellness 60-30-10 design system ဖြင့် Home Dashboard UI တည်ဆောက်ခြင်း (API/MySQL မချိတ်သေးဘဲ Sample data သာ သုံးမည်)။
  2. ယနေ့ Pure Alcohol (g) & WHO Standard Drinks summary card, Sleep duration card, Heart Rate card နှင့် Quick `+ Log Drink` CTA။
  3. Medical "safe/unsafe" verdict လုံးဝမပြဘဲ objective data သာ ပြသခြင်း။
  4. 6 UX states (Loading shimmer, Populated, Empty, Error, Overflow, Success) + Widget tests။
- **Doc**: `docs/phase-04-home-dashboard.md`

### Phase 05: Laravel Drink Log API
- **Branch**: `feat/drink-log-api`
- **လုပ်ဆောင်မည့်အချက်များ**:
  1. `drink_logs` migration (UUID primary key, soft deletes, composite index `(user_id, consumed_at)` နှင့် `(user_id, updated_at)`)။
  2. `DrinkLog` Model, `StoreDrinkLogRequest` / `UpdateDrinkLogRequest`, `DrinkLogPolicy` (မိမိ log ကိုသာ ကြည့်/ပြင်/ဖျက် ခွင့်)။
  3. `/api/v1/drink-logs` (`index`, `store`, `show`, `update`, `destroy`) — Server-side `pure_alcohol_g` ပြန်လည်တွက်ချက်ခြင်း။
  4. Feature tests: Auth required, Cross-user access `403` denial, validation errors, calculation accuracy။
- **Doc**: `docs/phase-05-drink-log-api.md`

### Phase 06: Flutter Drink Log Feature (Local SQLite CRUD)
- **Branch**: `feat/flutter-drink-log`
- **လုပ်ဆောင်မည့်အချက်များ**:
  1. Local SQLite `drink_logs` table (`sync_status`, `is_deleted`, `local_updated_at` ပါဝင်သည်)။
  2. 3-Tap Quick-Add Bottom Sheet (Beer, Wine, Highball presets + Custom ml/ABV slider/input)။
  3. Drink Log list, Edit, Soft Delete + Riverpod state management + Unit & Widget tests။
- **Doc**: `docs/phase-06-flutter-drink-log.md`

### Phase 07: Laravel Sleep & Heart Rate APIs
- **Branch**: `feat/sleep-heart-rate-api`
- **လုပ်ဆောင်မည့်အချက်များ**:
  1. `sleep_records` နှင့် `heart_rate_records` migrations (UUID PK, soft deletes, composite indexes)။
  2. Models, FormRequests, Policies, Controllers (`/api/v1/sleep-records`, `/api/v1/heart-rate-records`)။
  3. Server-side `duration_minutes` တွက်ချက်မှု + Full Feature Tests။
- **Doc**: `docs/phase-07-sleep-heart-rate-api.md`

### Phase 08: Flutter Sleep & Heart Rate Features
- **Branch**: `feat/flutter-sleep-hr`
- **လုပ်ဆောင်မည့်အချက်များ**:
  1. Sleep & Heart Rate Local SQLite tables & repositories။
  2. Clean input forms နှင့် daily/weekly trend cards (objective metrics only)။
  3. Home Dashboard ကို sample data မှ Local SQLite real data သို့ ချိတ်ဆက်ခြင်း + Tests။
- **Doc**: `docs/phase-08-flutter-sleep-hr.md`

### Phase 09: Offline-First Sync Engine & GitHub Actions CI/CD
- **Branch**: `feat/offline-sync-and-ci`
- **လုပ်ဆောင်မည့်အချက်များ**:
  1. Push Sync (pending local creates/updates/deletes -> API, client UUID ဖြင့် idempotent)။
  2. Pull Sync (`updated_since` & `include_deleted=1` -> SQLite upsert, Last-Write-Wins conflict resolution)။
  3. GitHub Actions `.github/workflows/ci.yml` (Laravel tests + Flutter analyze & tests ကို PR/Push တိုင်းတွင် auto-run)။
- **Doc**: `docs/phase-09-offline-sync.md`

---

## 4. Industry-Standard Git & Quality Rules Summary

- **Branch Naming**: `feat/<slug>`, `fix/<slug>`, `hotfix/<slug>`, `refactor/<slug>`, `docs/<slug>`, `ci/<slug>`, `chore/<slug>` — `main` ပေါ်တွင် တိုက်ရိုက် commit လုံးဝမလုပ်ရ။
- **Atomic Commits**: Feature/Fix တစ်ခုလျှင် သန့်ရှင်းသော logical commits များသာ လုပ်ပြီး `git diff` ကို အမြဲစစ်ဆေးရမည်။
- **Health & Security**:
  - `pure_alcohol_g = volume_ml * abv_percent / 100 * 0.789` (Server တွင် အမြဲပြန်တွက်ရမည်)။
  - WHO Standard Drink = `10.0g` (Configurable constant)။
  - Health data ကို log များတွင် လုံးဝမထုတ်ရ၊ Secrets များကို commit လုံးဝမလုပ်ရ။
  - User approval မရဘဲ `git push` လုံးဝမလုပ်ရ။
