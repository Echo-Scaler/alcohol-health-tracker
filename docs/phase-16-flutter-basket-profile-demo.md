# Phase 16: Multi-Item Drink Basket, Profile Age/Avatar Header & 1-Tap 7-Day Demo Data (`app/`)

## 1. ရည်ရွယ်ချက် (Objective)
Phase 15 Backend API နှင့် ချိတ်ဆက်၍ Flutter App တွင် **Multi-Item Drink Basket (`- 1 +` bottle/can/glass/cup/shot stepper)**, **SQLite v4 migration**, **Editable Profile Age + Home User Avatar Header**, နှင့် **1-Tap "Load 7-Day Demo Data"** တို့ကို တည်ဆောက်ခြင်းဖြစ်သည်။

## 2. အဓိက ပြောင်းလဲမှုများ
- **SQLite v4 & Models**:
  - `AppDatabase` version `4`: `drink_logs` table တွင် `quantity` (`DEFAULT 1`) နှင့် `unit_label` (`DEFAULT 'serving'`) additive column များ ထပ်ထည့်ပြီး `AlcoholCalculator`, `DrinkLog`, `DrinkLogRepository`, `DrinkLogController`, နှင့် `SyncService` တို့တွင် ချိတ်ဆက်ထားသည်။
- **Multi-Item Drink Basket (`QuickAddDrinkSheet`)**:
  - Drink တစ်မျိုးချင်းစီ ABV % မတူညီသဖြင့် `- 1 +` stepper + `bottle / can / glass / cup / shot / serving` unit selector + **`Add to Basket (+ Another Drink)`** ဖြင့် အမျိုးအစားစုံကို တစ်ခါတည်း ရွေးချယ်ပြီး သီးခြား record များအဖြစ် သိမ်းဆည်းနိုင်သည်။
- **Profile Age, Home Avatar & 1-Tap 7-Day Demo Data**:
  - `ProfileScreen` တွင် editable `Age (18–120)` field + `Load 7-Day Demo Data` button ထပ်ထည့်ပြီး `HomeDashboardScreen` AppBar တွင် User Avatar နှင့် empty-state 1-tap Demo Data loader ထည့်သွင်းထားသည်။

## 3. Verification Commands
```powershell
docker compose --profile tools run --rm flutter sh -c "flutter analyze --fatal-infos && flutter test"
```
