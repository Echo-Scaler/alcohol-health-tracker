# Phase 17: Health Calculation Audit & Personal Correlation Insights (`app/`)

## 1. ရည်ရွယ်ချက် (Objective)
Alcohol dosage, Sleep duration နှင့် Heart Rate တွက်ချက်မှုများကို audit လုပ်ပြီး ဆေးပညာ score/diagnosis/verdict များ မဖန်တီးဘဲ လူသားများ၏ ကျန်းမာရေးကို အမှန်တကယ် အထောက်အကူပြုနိုင်သော **Objective Personal Pattern Insights** ကို Home နှင့် History screen များတွင် ထည့်သွင်းခြင်းဖြစ်သည်။

## 2. တိကျသော တွက်ချက်မှု နည်းလမ်းများ (`HealthInsightsAnalyzer`)
- **Alcohol Dosage**: `pure_alcohol_g = volume_ml * quantity * abv_percent / 100 * 0.789`, `standard_drinks = pure_alcohol_g / standard_drink_g` (WHO `10.0g` default)။
- **Chronological 18-Hour Drink-to-Sleep Attribution**: ညဘက် သောက်ထားသော အရက်က နောက်တစ်နေ့ မနက် နိုးထသည့် အိပ်စက်ချိန်ပေါ် သက်ရောက်မှုကို တိကျစွာ တွက်နိုင်ရန် `[sleep_start_at - 18h, sleep_end_at]` window ဖြင့် Drinking Nights နှင့် Alcohol-Free Nights ကို ခွဲခြားနှိုင်းယှဉ်သည်။
- **3-Hour Pre-Bedtime Timing Check**: အိပ်ရာမဝင်မီ ၃ နာရီအတွင်း သောက်ခဲ့သော ညအရေအတွက် (`lateNightDrinkCount`) ကို ဖော်ပြသည်။
- **Heart Rate Baseline vs. Post-Drink Separation**: `resting`/`waking` baseline BPM နှင့် `post_drink` BPM ကို သီးခြားခွဲတွက်ပြီး objective `+delta bpm` ကို ပြသသည်။
- **Hydration Habit & Alcohol-Free Streak**: `todayStandardDrinks * 250 ml` (ယေဘုယျ ရေသောက်သတိပေးချက်) နှင့် ဆက်တိုက် `0 g` ရက်အရေအတွက်။

## 3. Verification Commands
```powershell
docker compose --profile tools run --rm flutter sh -c "flutter analyze --fatal-infos && flutter test"
```
