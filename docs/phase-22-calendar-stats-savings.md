# Phase 22: Monthly Calendar Heatmap, Advanced Alcohol Statistics & Financial Savings Tracker (Pillar C)

## ၁။ ရည်ရွယ်ချက် (Overview)
Phase 22 တွင် **History & Trends** screen ကို အဆင့်မြှင့်တင်၍ **Monthly Calendar Heatmap**, **Search / Filter / Sort & Custom Date Range**, **Month-over-Month Alcohol Statistics**, နှင့် **Financial Savings Tracker** တို့ကို Full-Stack Offline-First ပုံစံဖြင့် တည်ဆောက်ခဲ့ပါသည်။

---

## ၂။ Laravel API (`api/`) ပြောင်းလဲမှုများ
- **Migration** (`api/database/migrations/2026_12_09_070000_add_cost_and_savings_fields.php`):
  - `drink_logs`: optional `cost_amount` (`decimal(10, 2)`) ထပ်တိုးထားပါသည်။
  - `user_goals`: `currency_code` (`JPY`, `USD`, `MMK`, `EUR`, `GBP`), `avg_spend_per_drinking_day`, နှင့် `monthly_savings_goal` ထပ်တိုးထားပါသည်။
- **Validation & Resources**:
  - `StoreDrinkLogRequest`, `UpdateDrinkLogRequest`, `DrinkLogResource`, `DrinkLogController` တို့တွင် `cost_amount` validation & response ပါဝင်စေပါသည်။
  - `UpsertGoalRequest`, `UserGoalResource`, `GoalController` တို့တွင် financial savings goal fields များကို validate & persist လုပ်ပေးပါသည်။
- **Feature Tests**: `api/tests/Feature/Api/V1/DrinkCostAndSavingsGoalApiTest.php` ဖြင့် cost နှင့် savings goal validation/persistence ကို စစ်ဆေးအတည်ပြုထားပါသည်။

---

## ၃။ Flutter App (`app/`) ပြောင်းလဲမှုများ
- **SQLite Schema v7** (`app/lib/core/database/app_database.dart`):
  - `drink_logs.cost_amount` နှင့် `user_goals` (`currency_code`, `avg_spend_per_drinking_day`, `monthly_savings_goal`) columns များ ထပ်တိုးပြီး `SyncService` တွင် အပြည့်အစုံ sync လုပ်ပေးပါသည်။
- **Optional Cost Entry**: `QuickAddDrinkSheet` တွင် optional `Cost` input field ထည့်သွင်းထားပါသည်။
- **Pure-Dart Analytics** (`app/lib/features/history/domain/alcohol_stats_and_savings.dart`):
  - `MonthlyCalendarDayCell`: လအလိုက် နေ့စဉ် pure alcohol (g), drink count, cost နှင့် alcohol-free status
  - `AlcoholStatisticsReport`: Total pure alcohol (g), Standard drinks / day & / week, Drinking frequency (`%`), Average per drinking day, Alcohol-free days, နှင့် **Previous Month vs. Current Month Comparison** (zero medical verdicts)
  - `FinancialSavingsReport`: Monthly spend, Total logged spend, Alcohol-free days estimated savings (`alcohol_free_days × baseline`), နှင့် Personal savings goal progress (`%`)
- **2026 Editorial Bento UI**:
  - `MonthlyCalendarHeatmapCard`: Prev/Next month navigation, non-judgmental color intensity heatmap, နေ့ရက်တစ်ခုချင်းနှိပ်၍ timeline filter လုပ်နိုင်ခြင်း
  - `AlcoholStatisticsBentoCard`: Month-over-month comparison နှင့် objective alcohol metrics
  - `FinancialSavingsBentoCard` + `SavingsGoalEditorSheet`: Currency, average drinking-day spend, monthly savings goal editor နှင့် progress bar
  - `HistoryTimelineSection` & `HistoryTrendsScreen`: Search bar, Drink Category filter chips (`Beer`, `Wine`, `Whisky`, `Sake`, `Shochu`, `Cocktail`), Sort dropdown (`Newest`, `Oldest`, `Highest Alcohol`, `Highest Cost`), နှင့် Custom Date Range picker

---

## ၄။ စစ်ဆေးအတည်ပြုမှု (Verification)
- **Laravel API**: `docker compose exec -T api php artisan test` -> **63 passed (404 assertions)**
- **Flutter Analyze**: `flutter analyze --fatal-infos` -> **0 issues**
- **Flutter Tests**: `flutter test` -> **69 passed** (`alcohol_stats_and_savings_test.dart`, `calendar_stats_and_savings_ui_test.dart` at `360x780` zero-overflow အပါအဝင်)
