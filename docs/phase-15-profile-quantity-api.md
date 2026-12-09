# Phase 15: Drink Quantity/Units & Profile Age/Avatar Upload API (`api/`)

## 1. ရည်ရွယ်ချက် (Objective)
Multi-item Drink Basket (bottle/can/glass/cup/shot အရေအတွက်) နှင့် Full Editable Profile (`age` နှင့် real photo upload) တို့အတွက် Laravel Backend API ကို backward-compatible additive migration များဖြင့် တည်ဆောက်ခြင်းဖြစ်သည်။

## 2. Database & Formula Updates
- **Additive Migrations**:
  - `users`: `age` (`unsignedTinyInteger` nullable, `18..120`), `avatar_path` (`string` nullable)
  - `drink_logs`: `quantity` (`unsignedSmallInteger` default `1`, `1..50`), `unit_label` (`string(24)` default `'serving'` — `bottle`, `can`, `glass`, `cup`, `shot`, `serving`)
- **Authoritative Server Calculation (`AlcoholCalculatorService`)**:
  - `pure_alcohol_g = volume_ml * quantity * abv_percent / 100 * 0.789` (client values ignored; legacy requests without `quantity` default cleanly to `1`)

## 3. Profile & Avatar Upload Endpoints (`/api/v1/*`)
- `PATCH /api/v1/profile` & `PATCH /api/v1/auth/preferences`: `name`, `age` (`18..120`), `timezone`, `standard_drink_g` (`5..25`)
- `POST /api/v1/profile/avatar`: Multipart image upload (`jpg/jpeg/png/webp`, max `2048` KB), stores on `public` disk under `avatars/{user_id}/`, deletes previous avatar automatically, returns `UserResource` with `avatar_url`
- `DELETE /api/v1/profile/avatar`: Deletes uploaded avatar and clears `avatar_path`
- `DELETE /api/v1/auth/account`: Account ဖျက်သိမ်းသည့်အခါ uploaded avatar ကိုပါ အပြီးဖျက်ပေးသည်

## 4. Verification Commands
```powershell
docker compose exec -T api php artisan migrate --force
docker compose exec -T api php artisan storage:link
docker compose exec -T api php artisan test
```
