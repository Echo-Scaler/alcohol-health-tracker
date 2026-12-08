# Phase 02: Laravel Sanctum Authentication API (v1)

## 1. ရည်ရွယ်ချက် (Objective)
Flutter Mobile App (iOS & Android) မှ MySQL နှင့် တိုက်ရိုက်မချိတ်ဆက်ဘဲ REST API မှတစ်ဆင့် လုံခြုံစွာ ဝင်ရောက်အသုံးပြုနိုင်ရန် **Laravel Sanctum Token-Based Authentication API (`/api/v1/auth/*`)** နှင့် User ၏ Health Preferences (`timezone`, `standard_drink_g`) တို့ကို တည်ဆောက်ခြင်းဖြစ်သည်။

## 2. REST API v1 Endpoints

| Method | Endpoint | Middleware | Description |
| :--- | :--- | :--- | :--- |
| `POST` | `/api/v1/auth/register` | `throttle:auth-register` | အကောင့်အသစ်ဖွင့်ပြီး Sanctum Bearer token (`201`) ပြန်ပေးသည် |
| `POST` | `/api/v1/auth/login` | `throttle:auth-login` | Login စစ်ဆေးပြီး Sanctum Bearer token (`200`) ပြန်ပေးသည် |
| `GET` | `/api/v1/auth/me` | `auth:sanctum` | လက်ရှိ authenticated user profile နှင့် effective WHO standard drink constant (`200`) ပြန်ပေးသည် |
| `POST` | `/api/v1/auth/logout` | `auth:sanctum` | လက်ရှိ device ၏ access token တစ်ခုတည်းကိုသာ revoke လုပ်သည် (`200`) |

### Example Response (`register` / `login`)
```json
{
  "token": "1|plainTextSanctumToken...",
  "token_type": "Bearer",
  "user": {
    "id": 1,
    "name": "Aung Kyaw",
    "email": "aung@example.com",
    "timezone": "Asia/Yangon",
    "standard_drink_g": null,
    "effective_standard_drink_g": 10,
    "created_at": "2026-12-08T01:30:00+00:00"
  }
}
```

## 3. Security & Architecture Decisions
- **Additive Schema Migration**: မူလ `users` migration ကို မပြင်ဘဲ `2026_12_08_010000_add_health_preferences_to_users_table.php` ဖြင့် `timezone` (`UTC` default) နှင့် `standard_drink_g` (nullable override, fallback = WHO `10.0g`) ကို ထပ်ထည့်ထားပြီး `migrate:rollback --step=1` ဖြင့် ဘေးကင်းစွာ ပြန်ဖြုတ်နိုင်သည်။
- **Input Validation (`FormRequest`)**: `RegisterRequest` နှင့် `LoginRequest` တို့တွင် email ကို lowercase/trim normalize လုပ်ပြီး `Password::min(8)->letters()->numbers()`, `timezone:all`, `standard_drink_g` (`1..50`) တို့ကို တင်းကျပ်စွာ စစ်ဆေးသည်။
- **Anti-Enumeration & Rate Limiting**:
  - `login` တွင် email မရှိခြင်းနှင့် password မှားခြင်းအတွက် တူညီသော generic error message (`The provided credentials are incorrect.`) ကိုသာ ပြန်သည်။
  - `auth-login` (`5/min` per email + IP) နှင့် `auth-register` (`5/min` per IP) rate limiter များ ထည့်သွင်းထားသည်။
- **Token Lifecycle**:
  - `config/sanctum.php` တွင် `SANCTUM_TOKEN_EXPIRATION` (default `43200` minutes = 30 days) ဖြင့် token သက်တမ်း သတ်မှတ်ထားသည်။
  - `logout` သည် လက်ရှိ device ၏ token (`currentAccessToken()`) တစ်ခုတည်းကိုသာ ဖျက်သဖြင့် အခြား device များ၏ session မပြတ်တောက်ပါ။
- **Zero Sensitive Data Exposure**: `UserResource` တွင် `password` နှင့် `remember_token` ကို လုံးဝ မထည့်ဘဲ credentials/health data များကို log မထုတ်ပါ။

## 4. ပြင်ဆင်/ဖန်တီးခဲ့သော ဖိုင်များ
- `api/database/migrations/2026_12_08_010000_add_health_preferences_to_users_table.php` — `users` table health preferences migration
- `api/app/Models/User.php` — `HasApiTokens`, fillable attributes, `effectiveStandardDrinkGrams()`
- `api/database/factories/UserFactory.php` — `timezone`, `standard_drink_g` defaults
- `api/config/sanctum.php`, `api/.env.example` — env-configurable Sanctum token expiration
- `api/app/Providers/AppServiceProvider.php` — `auth-login` & `auth-register` rate limiters
- `api/app/Http/Requests/V1/Auth/RegisterRequest.php` & `LoginRequest.php` — FormRequest validation
- `api/app/Http/Resources/V1/UserResource.php` — User API response resource
- `api/app/Http/Controllers/Api/V1/AuthController.php` — `register`, `login`, `me`, `logout`
- `api/routes/api.php` — `/api/v1/auth/*` routes
- `api/tests/Feature/Api/V1/AuthApiTest.php` — Feature tests 8 ခု

## 5. Verification Commands
```powershell
docker compose exec -T api php artisan migrate
docker compose exec -T api php artisan migrate:rollback --step=1
docker compose exec -T api php artisan migrate
docker compose exec -T api php artisan test
```
