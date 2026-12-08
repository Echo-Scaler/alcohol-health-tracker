# Phase 01: Monorepo, Docker Environment & Pure Alcohol Calculation Foundation

## 1. ရည်ရွယ်ချက် (Objective)
Alcohol & Health Tracking App (iOS & Android) အတွက် Production-ready Monorepo (`app/`, `api/`, `docs/`)၊ Docker Compose development/test environment နှင့် WHO Standard Drink (`10.0g`) အခြေခံ Pure Alcohol တွက်ချက်မှု Foundation ကို တည်ဆောက်ခြင်းဖြစ်သည်။

## 2. တည်ဆောက်ခဲ့သော Architecture & Docker Stack
- **Monorepo Structure**:
  - `app/` — Flutter (iOS & Android) + Riverpod, GoRouter, Dio, SQLite, `flutter_secure_storage`, UUID
  - `api/` — Laravel 13 + Laravel Sanctum (MySQL 8.0 နှင့် ချိတ်ဆက်ထားသည်)
  - `docs/` — Burmese Markdown Documentation
- **Docker Services (`docker-compose.yml`)**:
  - `mysql` (`mysql:8.0`): `InnoDB` + `utf8mb4_unicode_ci` + healthcheck ပါဝင်သည်။
  - `api` (`docker/api/Dockerfile`, PHP 8.3 CLI + Composer 2): `http://localhost:8000` တွင် Laravel API ကို run သည်။
  - `flutter` (`docker/flutter/Dockerfile`, `ghcr.io/cirruslabs/flutter:stable`, profile `tools`): persistent `flutter_pub_cache` volume ဖြင့် `flutter analyze` နှင့် `flutter test` ကို run နိုင်သည်။

## 3. Health Calculation Rules (WHO Standard)
- **Pure Alcohol Formula**:
  $$\text{pure\_alcohol\_g} = \text{volume\_ml} \times \frac{\text{abv\_percent}}{100} \times 0.789$$
- **WHO Standard Drink Constant**: Default `10.0g` (Configurable constant: Laravel တွင် `api/config/health.php` မှ `HEALTH_STANDARD_DRINK_GRAMS`၊ Flutter တွင် `app/lib/core/config/health_constants.dart` မှ `--dart-define=STANDARD_DRINK_GRAMS`)။
- **Server-Side Authority**: Flutter ဘက်မှ တွက်ချက်မှုသည် offline preview အတွက်သာ ဖြစ်ပြီး Server ဘက်တွင် `AlcoholCalculatorService` ဖြင့် အမြဲပြန်လည်တွက်ချက် သိမ်းဆည်းမည်။
- **Non-Medical Disclaimer**: Medical score, diagnosis သို့မဟုတ် "Safe/Unsafe" verdict များ လုံးဝ မပါဝင်ပါ။

## 4. အဓိက ဖန်တီး/ပြင်ဆင်ခဲ့သော ဖိုင်များ
- **Root / Docker**:
  - `.gitignore`, `.env.example`, `docker-compose.yml`, `docker/api/Dockerfile`, `docker/flutter/Dockerfile`
- **Laravel API (`api/`)**:
  - `api/config/health.php` — Ethanol density (`0.789`) နှင့် WHO standard drink constant (`10.0g`)
  - `api/app/Services/AlcoholCalculatorService.php` — Pure alcohol (g) နှင့် standard drinks တွက်ချက်သည့် service
  - `api/tests/Unit/AlcoholCalculatorServiceTest.php` — Health calculation unit tests
  - `api/.env.example` — Docker MySQL နှင့် health constant template
- **Flutter App (`app/`)**:
  - `app/lib/core/config/app_env.dart` — `--dart-define=API_BASE_URL` env config
  - `app/lib/core/config/health_constants.dart` — WHO standard drink constant (`10.0g`)
  - `app/lib/core/utils/alcohol_calculator.dart` — Client preview calculator
  - `app/lib/core/theme/app_theme.dart` — Calm Wellness Editorial Light/Dark Theme Tokens (`tabular-nums`, `>= 48dp` touch targets)
  - `app/lib/app.dart`, `app/lib/main.dart` — Riverpod `ProviderScope` app shell
  - `app/test/core/utils/alcohol_calculator_test.dart`, `app/test/widget_test.dart` — Unit & Widget tests

## 5. အသုံးပြုပုံ & စစ်ဆေးပုံ (Docker Commands)
```powershell
# MySQL နှင့် Laravel API ကို စတင်ရန်
docker compose up -d mysql api

# Laravel migrations & tests run ရန်
docker compose exec -T api php artisan migrate
docker compose exec -T api php artisan test

# Flutter analyze & tests run ရန်
docker compose --profile tools run --rm flutter flutter analyze
docker compose --profile tools run --rm flutter flutter test
```
