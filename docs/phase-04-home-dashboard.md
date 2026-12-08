# Phase 04: Modern Home Dashboard UI (Sample Data Only)

## 1. ရည်ရွယ်ချက် (Objective)
iOS နှင့် Android အတွက် ရှင်းလင်းချောမွေ့ပြီး ခေတ်မီသော **Calm Wellness Editorial Bento Home Dashboard UI** ကို **Sample Data သီးသန့်** ဖြင့် တည်ဆောက်ခြင်းဖြစ်သည်။ ဤ Phase တွင် REST API သို့မဟုတ် MySQL ကို မခေါ်သေးဘဲ UI hierarchy၊ UX state များနှင့် WHO pure alcohol metric display တို့ကို အဓိက စမ်းသပ်အတည်ပြုသည်။

## 2. UI/UX Design & Health Rules
- **Single Dominant Focal Point**: `AlcoholHeroCard` တွင် ယနေ့စုစုပေါင်း Pure Alcohol (`g`) နှင့် WHO Standard Drinks (`10.0g` unit — `AlcoholCalculator` ဖြင့် တွက်ချက်ထားသည်) နှင့် 7-day trend bar chart ကို `FontFeature.tabularFigures()` (`tabular-nums`) ဖြင့် ပြသထားသည်။
- **2-Column Bento Health Cards**: `HealthBentoRow` တွင် Sleep Duration (`7h 20m`, Indigo) နှင့် Heart Rate (`62 bpm`, Rose) တို့ကို overflow-safe layout ဖြင့် ပြသထားသည်။
- **Today's Drink Logs & Empty State**: ယနေ့သောက်သုံးထားသော sample drink စာရင်း (သို့မဟုတ် မရှိသေးပါက `+ Log Drink` CTA ပါဝင်သော Empty State Card) ကို `TodayDrinkListSection` ဖြင့် ခွဲထုတ်ထားသည်။
- **Complete UX States**: Populated, Empty, Loading (`HomeDashboardSkeleton`), Error + Retry, Narrow Mobile (`360x780`) Overflow-Free နှင့် `+ Log Drink` preview snackbar feedback တို့ အားလုံး ပါဝင်သည်။
- **Non-Medical Rule**: Medical score, diagnosis သို့မဟုတ် "Safe / Unsafe" verdict များ လုံးဝ မပါဝင်ဘဲ objective tracking summary ဖြစ်ကြောင်း disclaimer ထည့်သွင်းထားသည်။
- **Zero Business Logic in UI**: Sample data နှင့် alcohol totals အားလုံးကို Riverpod (`homeDashboardProvider`) နှင့် `AlcoholCalculator` ထဲတွင်သာ ထားရှိသည်။

## 3. ပြင်ဆင်/ဖန်တီးခဲ့သော ဖိုင်များ (`app/` သီးသန့်)
- `app/lib/features/home/domain/home_dashboard_models.dart` — Immutable dashboard models & `AlcoholCalculator` totals
- `app/lib/features/home/data/sample_home_dashboard_data.dart` — Deterministic populated & empty sample datasets
- `app/lib/features/home/presentation/home_dashboard_provider.dart` — Riverpod `HomeDashboardNotifier`
- `app/lib/features/home/presentation/widgets/alcohol_hero_card.dart` — Hero metric card + 7-day mini bar chart
- `app/lib/features/home/presentation/widgets/health_bento_row.dart` — Sleep & Heart Rate 2-column Bento row
- `app/lib/features/home/presentation/widgets/today_drink_list_section.dart` — Drink log list + empty state CTA
- `app/lib/features/home/presentation/widgets/home_dashboard_skeleton.dart` — Loading skeleton placeholders
- `app/lib/features/home/presentation/home_dashboard_screen.dart` — Home Dashboard Screen + FAB
- `app/lib/core/router/app_router.dart` — `/home` route ကို `HomeDashboardScreen` ဖြင့် ချိတ်ဆက်ခြင်း
- `app/test/features/home/presentation/home_dashboard_screen_test.dart` & `app/test/features/auth/presentation/auth_flow_widget_test.dart` — Widget tests

## 4. Verification Commands
```powershell
docker compose --profile tools run --rm flutter flutter analyze --fatal-infos
docker compose --profile tools run --rm flutter flutter test
```
