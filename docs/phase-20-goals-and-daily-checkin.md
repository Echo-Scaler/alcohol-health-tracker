# Phase 20: Personalized Goals & Daily Mood Check-in (v2.0 Pillar A)

## ၁။ ရည်ရွယ်ချက် (Objective)
User များအနေဖြင့် မိမိတို့၏ နေ့စဉ်/အပတ်စဉ် သောက်သုံးမှု ပန်းတိုင် (Personal Goals) နှင့် Alcohol-Free Days များကို စိတ်ဖိစီးမှုကင်းစွာ သတ်မှတ်နိုင်ရန်နှင့် နေ့စဉ် စိတ်အခြေအနေ (Mood), Stress, Energy, Anxiety တို့ကို စက္ကန့် ၂၀ အတွင်း မှတ်တမ်းတင်နိုင်ရန် Full-Stack Offline-First စနစ်ဖြင့် တည်ဆောက်ခြင်း ဖြစ်ပါသည်။

- **Non-Judgmental UX**: Goal ကျော်လွန်သွားသည့်အခါ အနီရောင်အပြစ်တင်စာ (shame / failed) မပြဘဲ Warm Editorial Amber အရောင်ဖြင့် အားပေးစကား (`One day never defines your progress`) ကိုသာ ပြသပါသည်။
- **Non-Medical Boundary**: မည်သည့် Medical Diagnosis, Score သို့မဟုတ် Safe/Unsafe Verdict မျှ မထည့်သွင်းပါ။

---

## ၂။ Laravel API (`api/`) ပြောင်းလဲမှုများ
1. **Migrations**:
   - `2026_12_09_050000_create_user_goals_table.php` (`user_id` unique FK, `daily_max_standard_drinks`, `weekly_max_standard_drinks`, `weekly_alcohol_free_days_target` default `2`, `is_paused`, `paused_at`).
   - `2026_12_09_050100_create_daily_check_ins_table.php` (UUID PK, `check_in_date`, `mood`, `stress_level`, `energy_level`, `anxiety_level` `1..5`, `is_alcohol_free_day`, `note`, `softDeletes()`, composite indexes).
2. **Models, Policy, Validation & Resources**:
   - `UserGoal`, `DailyCheckIn`, `DailyCheckInPolicy` (user သည် မိမိ record ကိုသာ ကြည့်/ပြင်/ဖျက်နိုင်ခြင်း).
   - `UpsertGoalRequest`, `StoreDailyCheckInRequest`, `UpdateDailyCheckInRequest`.
   - `UserGoalResource`, `DailyCheckInResource`.
3. **Endpoints (`/api/v1/`, `auth:sanctum`)**:
   - `GET /api/v1/goals`, `PUT /api/v1/goals` (`GoalController`).
   - `GET/POST/PATCH/DELETE /api/v1/daily-check-ins` (`DailyCheckInController`, `updated_since` & `include_deleted=1` sync filter ပါဝင်).
4. **Privacy & Export**:
   - `GET /api/v1/export` တွင် `goal` နှင့် `daily_check_ins` ကို ထည့်သွင်းထားပါသည်။
   - `DELETE /api/v1/auth/account` တွင် `user_goals` နှင့် `daily_check_ins` (trashed အပါအဝင်) ကို အပြီးတိုင် ဖျက်ပေးပါသည်။

---

## ၃။ Flutter App (`app/`) ပြောင်းလဲမှုများ
1. **Offline Database (`SQLite v5`) & Web Fallback**:
   - `AppDatabase` version `4 -> 5` တိုးမြှင့်ပြီး `user_goals` နှင့် `daily_check_ins` table များ ထည့်သွင်းခြင်း၊ `clearHealthTables()` တွင် ပါဝင်စေခြင်း။
   - `GoalLocalStore` နှင့် `CheckInLocalStore` တို့တွင် `kIsWeb` in-memory fallback ပါဝင်ပါသည်။
2. **Sync Engine**:
   - `SyncService` နှင့် `SyncController` တွင် `/goals` နှင့် `/daily-check-ins` (LWW + soft-delete sync) ကို ပေါင်းစပ်ထားပါသည်။
3. **2026 Bento UI (`HomeDashboardScreen`)**:
   - `GoalProgressBentoCard` & `GoalEditorSheet`: Daily/Weekly pace, 7-day Alcohol-Free Days progress, Pause/Resume toggle, နှင့် Warm Encouragement Banner။
   - `DailyCheckInBentoCard` & `QuickCheckInSheet`: Mood / Stress / Energy / Anxiety (`1–5`) tactile chips, Alcohol-Free Day reflection switch နှင့် optional note။

---

## ၄။ စစ်ဆေးအတည်ပြုမှု (Verification)
- **Laravel PHPUnit**: `57 passed (335 assertions)` — `GoalAndDailyCheckInApiTest` (auth, pause/resume, scale validation, cross-user 403 policy, soft-delete sync, export & account deletion).
- **Flutter Analyze & Tests**: `flutter analyze --fatal-infos` (0 issues) နှင့် `GoalProgressEvaluator` unit tests + `360x780` zero-overflow widget tests pass ဖြစ်ပါသည်။
