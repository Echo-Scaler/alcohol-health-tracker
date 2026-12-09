# Phase 19: 2026 Chart Craft Fix & Visual Formula Breakdown (`app/`)

## 1. ရည်ရွယ်ချက် (Objective)
Desktop/Web width တွင် 7-Day Trend Bar များ အဝိုင်းကြီး (chubby oval blobs) ဖြစ်နေသော visual defect ကို Oura / Apple Health 2026 style **fixed-width (`16px` 7D / `6px` 30D) tracked capsule bars** ဖြင့် ပြင်ဆင်ပြီး `How it's calculated` panel ကို structured visual formula rows + live math example ဖြင့် အဆင့်မြှင့်တင်ခြင်းဖြစ်သည်။

## 2. အဓိက ပြင်ဆင်ချက်များ
- **`AlcoholHeroCard` & `HistorySummaryBento`**: Fixed slim capsule bar width (`16px` 7D / `6px` 30D) + full-height stone/charcoal vertical tracks + `tabular-nums` gram readout (`28g`, `14g`) + botanical dot for `0g` days + `Today` highlight pill။
- **`PersonalInsightsBentoCard`**: Expandable `How it's calculated` ကို semantic icon rows + live today calculation example ဖြင့် အဆင့်မြှင့်တင်ထားသည်။

## 3. Verification Commands
```powershell
docker compose --profile tools run --rm flutter sh -c "flutter analyze --fatal-infos && flutter test"
```
