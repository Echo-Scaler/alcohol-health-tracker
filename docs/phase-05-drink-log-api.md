# Phase 05: Laravel Drink Log API (v1)

## 1. ရည်ရွယ်ချက် (Objective)
Laravel REST API (`api/`) တွင် User တစ်ဦးချင်းစီ၏ သောက်သုံးမှုမှတ်တမ်းများကို လုံခြုံစွာ သိမ်းဆည်း/စီမံနိုင်ရန် **Drink Log CRUD API (`/api/v1/drink-logs`)** ကို UUID primary key, Soft Deletes, Authorization Policy နှင့် Server-side Pure Alcohol တွက်ချက်မှုတို့ဖြင့် တည်ဆောက်ခြင်းဖြစ်သည်။

## 2. Database Schema (`drink_logs`)
- **Primary Key**: `id` (`CHAR(36)` UUID — client-generated offline UUID သို့မဟုတ် server-generated UUID v4)
- **Ownership**: `user_id` (`FOREIGN KEY -> users.id`, `ON DELETE CASCADE`)
- **Columns**: `drink_name`, `category` (`beer`, `wine`, `spirits`, `cocktail`, `sake`, `other`), `volume_ml` (`1..5000`), `abv_percent` (`0.00..100.00`), `pure_alcohol_g` (server calculated), `consumed_at` (UTC), `note`, `timestamps()`, `deleted_at` (Soft Deletes)
- **Indexes**: `(user_id, consumed_at)` နှင့် `(user_id, updated_at)`

## 3. REST API v1 Endpoints (`auth:sanctum`)

| Method | Endpoint | Policy / Scope | Description |
| :--- | :--- | :--- | :--- |
| `GET` | `/api/v1/drink-logs` | `auth()->user()->drinkLogs()` | List own logs (`from`, `to`, `updated_since`, `include_deleted`, `per_page`) |
| `POST` | `/api/v1/drink-logs` | `DrinkLogPolicy@create` | Create log + server-side `pure_alcohol_g` calculation (`201`) |
| `GET` | `/api/v1/drink-logs/{drinkLog}` | `DrinkLogPolicy@view` | Single own log (`200`, cross-user -> `403`) |
| `PUT/PATCH` | `/api/v1/drink-logs/{drinkLog}` | `DrinkLogPolicy@update` | Update own log + server-side recalculation (`200`, cross-user -> `403`) |
| `DELETE` | `/api/v1/drink-logs/{drinkLog}` | `DrinkLogPolicy@delete` | Soft delete own log (`204`, cross-user -> `403`) |

## 4. Security & Health Calculation Rules
- **Server-Side Authority**: Client မှ ပေးပို့သော `pure_alcohol_g` နှင့် `user_id` တန်ဖိုးများကို လုံးဝ မယုံကြည်ဘဲ `AlcoholCalculatorService::calculatePureAlcoholGrams()` (`volume_ml * abv_percent / 100 * 0.789`) နှင့် `$request->user()->id` ဖြင့်သာ အမြဲတွက်ချက် သိမ်းဆည်းသည်။
- **IDOR Prevention**: `DrinkLogPolicy` ဖြင့် အခြား user ၏ log ကို `show`, `update`, `destroy` လုပ်ခွင့်မပြု (`403 Forbidden`)။
- **FormRequest Validation**: `StoreDrinkLogRequest` နှင့် `UpdateDrinkLogRequest` ဖြင့် input အားလုံးကို စစ်ဆေးသည်။
- **No Medical Verdicts**: Medical score သို့မဟုတ် "safe/unsafe" verdict လုံးဝ မပါဝင်ပါ။

## 5. ပြင်ဆင်/ဖန်တီးခဲ့သော ဖိုင်များ (`api/` နှင့် `docs/` သီးသန့်)
- `api/database/migrations/2026_12_08_020000_create_drink_logs_table.php`
- `api/app/Models/DrinkLog.php`, `api/app/Models/User.php`, `api/database/factories/DrinkLogFactory.php`
- `api/app/Policies/DrinkLogPolicy.php`
- `api/app/Http/Requests/V1/DrinkLog/StoreDrinkLogRequest.php`, `UpdateDrinkLogRequest.php`
- `api/app/Http/Resources/V1/DrinkLogResource.php`
- `api/app/Http/Controllers/Api/V1/DrinkLogController.php`, `api/routes/api.php`
- `api/tests/Feature/Api/V1/DrinkLogApiTest.php`

## 6. Verification Commands
```powershell
docker compose exec -T api php artisan migrate
docker compose exec -T api php artisan migrate:rollback --step=1
docker compose exec -T api php artisan migrate
docker compose exec -T api php artisan test
```
