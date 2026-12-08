# Phase 07: Laravel Sleep & Heart Rate APIs (v1)

## 1. ရည်ရွယ်ချက် (Objective)
Laravel REST API (`api/`) တွင် User တစ်ဦးချင်းစီ၏ အိပ်စက်ချိန် (`sleep_records`) နှင့် နှလုံးခုန်နှုန်း (`heart_rate_records`) မှတ်တမ်းများကို လုံခြုံစွာ သိမ်းဆည်း/စီမံနိုင်ရန် CRUD API များကို UUID primary key, Soft Deletes, Authorization Policies နှင့် Server-side validation/calculation တို့ဖြင့် တည်ဆောက်ခြင်းဖြစ်သည်။

## 2. Database Schema
- **`sleep_records`**: `id` (UUID PK), `user_id` (FK cascade), `sleep_start_at` (UTC), `sleep_end_at` (UTC), `duration_minutes` (server calculated `1..1440`), `quality_rating` (`1..5` nullable), `note`, `timestamps()`, `deleted_at`, indexes `(user_id, sleep_start_at)` & `(user_id, updated_at)`။
- **`heart_rate_records`**: `id` (UUID PK), `user_id` (FK cascade), `bpm` (`30..250`), `context` (`resting`, `waking`, `post_drink`, `other`), `measured_at` (UTC), `note`, `timestamps()`, `deleted_at`, indexes `(user_id, measured_at)` & `(user_id, updated_at)`။

## 3. REST API v1 Endpoints (`auth:sanctum`)
- `/api/v1/sleep-records` (`GET`, `POST`, `GET /{id}`, `PUT/PATCH /{id}`, `DELETE /{id}`) — `from`, `to`, `updated_since`, `include_deleted`, `per_page` filters ပါဝင်သည်။
- `/api/v1/heart-rate-records` (`GET`, `POST`, `GET /{id}`, `PUT/PATCH /{id}`, `DELETE /{id}`) — `from`, `to`, `updated_since`, `include_deleted`, `per_page` filters ပါဝင်သည်။

## 4. Security & Domain Rules
- **Server-Side Duration Authority**: `sleep_records.duration_minutes` ကို client မှ ပို့လာသည့်တန်ဖိုး မယုံကြည်ဘဲ `sleep_start_at` နှင့် `sleep_end_at` မှ Server ဘက်တွင်သာ အမြဲတွက်ချက်ပြီး `1..1440` minutes အတွင်း စစ်ဆေးသည်။
- **Owner-Only Policies**: `SleepRecordPolicy` နှင့် `HeartRateRecordPolicy` ဖြင့် cross-user access အားလုံးကို `403 Forbidden` ဖြင့် တားဆီးထားသည်။
- **No Medical Verdicts**: Medical score သို့မဟုတ် diagnosis မပါဝင်ပါ။

## 5. Verification Commands
```powershell
docker compose exec -T api php artisan migrate
docker compose exec -T api php artisan migrate:rollback --step=2
docker compose exec -T api php artisan migrate
docker compose exec -T api php artisan test
```
