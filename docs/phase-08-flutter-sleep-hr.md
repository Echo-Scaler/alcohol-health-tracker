# Phase 08: Flutter Sleep & Heart Rate Features (2026 Modern Bento UI & SQLite v2)

## 1. ရည်ရွယ်ချက် (Objective)
Home Dashboard ရှိ Sleep နှင့် Heart Rate Bento Card များကို Sample data မှ **100% Live Offline-First Local SQLite v2** သို့ ချိတ်ဆက်ပြီး၊ Bento Card များကို တိုက်ရိုက်နှိပ်၍ 2026 Modern Editorial Quick-Log Bottom Sheet ဖြင့် မှတ်တမ်းတင်နိုင်ရန် တည်ဆောက်ခြင်းဖြစ်သည်။

## 2. Local SQLite v2 Upgrade (`app_database.dart`)
- Database version ကို `1 -> 2` သို့ မြှင့်ပြီး `onCreate` နှင့် `onUpgrade` နှစ်ခုလုံးတွင် `sleep_records` နှင့် `heart_rate_records` table များ (UUID PK, `sync_status`, `is_deleted`, composite indexes) ဖန်တီးထားသည်။

## 3. 2026 Modern Editorial Bento UI
- **Tappable Bento Cards (`health_bento_row.dart`)**: Sleep (Indigo) နှင့် Heart Rate (Rose) Bento Card များတွင် `+` affordance နှင့် `InkWell` ထည့်ထားပြီး `tabular-nums` metric display ဖြင့် ချက်ချင်းပြသသည်။
- **QuickAddSleepSheet**: Tonal Indigo live duration preview, 1-tap presets (`6h`, `7h`, `7h 30m`, `8h`), custom hours/minutes (`1..1440 min` validation), subjective quality `1–5` chips။
- **QuickAddHeartRateSheet**: Tonal Rose live BPM preview, quick BPM chips (`58`, `62`, `68`, `75`), custom BPM (`30..250` validation), context chips (`Resting`, `Waking`, `Post-Drink`, `Other`)။

## 4. Verification Commands
```powershell
docker compose --profile tools run --rm flutter flutter analyze --fatal-infos
docker compose --profile tools run --rm flutter flutter test
```
