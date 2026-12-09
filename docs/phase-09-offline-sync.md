# Phase 09: Offline Sync Engine (SQLite <-> Laravel REST API)

## 1. ရည်ရွယ်ချက် (Objective)
Flutter App ၏ Local SQLite (`drink_logs`, `sleep_records`, `heart_rate_records`) နှင့် Laravel REST API v1 တို့ကြား **Offline-First Idempotent Push/Pull Sync Engine** နှင့် **Last-Write-Wins (LWW) Conflict Resolution** ကို တည်ဆောက်ပြီး Home Dashboard တွင် Sync Status Pill နှင့် Pull-to-Refresh တို့ကို ချိတ်ဆက်ခြင်းဖြစ်သည်။

## 2. Sync Architecture & Conflict Resolution
- **Push Pending (`sync_status = 'pending'`)**:
  - Soft-deleted records (`is_deleted = 1`) ကို `DELETE /api/v1/{resource}/{id}` ပို့ပြီး `204`/`404` ရပါက `sync_status = 'synced'` မှတ်သည်။
  - Active records များကို client-generated UUID ဖြင့် `POST` (duplicate UUID `422` ဖြစ်ပါက `PUT` fallback) ပို့ပြီး Server မှ ပြန်ပေးသော authoritative `pure_alcohol_g` / `duration_minutes` တန်ဖိုးများကို SQLite တွင် ပြန်လည်သိမ်းဆည်းသည်။
- **Pull & Last-Write-Wins (LWW)**:
  - `GET /api/v1/{resource}?include_deleted=1&per_page=100` ဖြင့် remote records များကို ဆွဲယူပြီး UTC `updated_at` နှိုင်းယှဉ်၍ နောက်ဆုံးပြင်ဆင်ထားသော record ကို အတည်ပြုသိမ်းဆည်းသည်။
- **Graceful Offline Handling**: Network connection error / timeout ဖြစ်ပါက `SyncStatus.offline` ပြသပြီး local pending data များ လုံးဝ မပျောက်ဆုံးပါ။

## 3. Sync UX on Home Dashboard
- **AppBar `SyncStatusPill`**: `Synced`, `Pending (N)`, `Syncing`, `Offline`, `Retry` status များကို calm tonal pill ဖြင့် ပြသပြီး နှိပ်၍ manual sync နိုင်သည်။
- **Pull-to-Refresh & Auto-Sync**: Login/Session restore ပြီးသည်နှင့် အလိုအလျောက် sync လုပ်ပြီး Home Dashboard တွင် Pull-to-Refresh ဖြင့်လည်း sync နိုင်သည်။

## 4. Verification Commands
```powershell
docker compose --profile tools run --rm flutter flutter analyze --fatal-infos
docker compose --profile tools run --rm flutter flutter test
```
