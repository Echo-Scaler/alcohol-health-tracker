# Phase 10: 2026 Modern Navigation Shell & History/Trends Screen

## 1. ရည်ရွယ်ချက် (Objective)
Flutter App ကို Single-Screen Dashboard မှ **Stateful Multi-Tab Wellness App** အဖြစ် အဆင့်မြှင့်တင်ပြီး **7D / 30D Objective Trends Summary Bento** နှင့် **Unified Filterable Timeline (Drink, Sleep, Heart Rate Edit/Soft-Delete)** တို့ကို တည်ဆောက်ခြင်းဖြစ်သည်။

## 2. Navigation & Architecture Decisions
- **GoRouter `StatefulShellRoute.indexedStack`**:
  - `Home` (`/home`) နှင့် `History` (`/history`) tab ၂ ခုကြား ကူးပြောင်းရာတွင် scroll position နှင့် state များ မပျောက်ဆုံးဘဲ ထိန်းသိမ်းပေးသည်။
  - Material 3 `NavigationBar` (`AppNavigationShell`) တွင် 60-30-10 Calm Wellness surface၊ hairline top border နှင့် `>= 48dp` touch target များကို အသုံးပြုထားသည်။
- **Pure-Dart Domain Aggregation (`HistoryAggregator`)**:
  - UI widget ထဲတွင် business logic မထည့်ဘဲ `HistoryAggregator` ဖြင့် 7D/30D windowing, local-calendar day grouping, total pure alcohol (`g`), standard drinks, alcohol-free days, average sleep duration နှင့် average heart rate (`bpm`) တို့ကို တွက်ချက်သည်။
  - ဆေးပညာ score သို့မဟုတ် "Safe / Unsafe" verdict များ လုံးဝ မထည့်သွင်းပါ။
- **Full Edit & Soft-Delete Parity**:
  - `QuickAddSleepSheet` နှင့် `QuickAddHeartRateSheet` တို့တွင် `existingRecord` support ထပ်ထည့်ထားသဖြင့် History timeline ပေါ်ရှိ မည်သည့် Drink, Sleep, Heart Rate record ကိုမဆို tap နှိပ်၍ Edit / Soft-Delete ပြုလုပ်နိုင်သည်။ ပြင်ဆင်/ဖျက်သိမ်းတိုင်း `sync_status = 'pending'` မှတ်၍ Phase 09 Offline Sync Engine နှင့် ချိတ်ဆက်အလုပ်လုပ်သည်။

## 3. 2026 UI/UX Craft & Laws of UX Coverage
- **Hick's Law & Jakob's Law**: Primary tab ၂ ခု (`Home`, `History`) နှင့် ရှင်းလင်းသော `Last 7 Days` / `Last 30 Days` segmented toggle။
- **UX Archive 6-State Matrix**: Loading Skeleton, Ideal Populated Bento + Timeline, Empty & Filter-Empty (`Reset filter` 1-click recovery), Narrow Viewport (`360x780`) overflow-safe, Inline Error/Retry, နှင့် Haptic feedback။

## 4. Verification Commands
```powershell
docker compose --profile tools run --rm flutter sh -c "flutter analyze --fatal-infos && flutter test"
```
