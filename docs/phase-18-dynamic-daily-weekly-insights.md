# Phase 18: Dynamic Daily & Weekly Health Insights + Safe Hydration Cap (`app/`)

## 1. ရည်ရွယ်ချက် (Objective)
User ၏ feedback နှင့် screenshot စစ်ဆေးချက်အရ `PersonalInsightsBentoCard` ကို static all-or-nothing ပုံစံမှ **Dynamic Daily (`Today`) + Weekly (`7-Day`)** ခွဲခြားပြသမှု၊ **Safe Hydration Cap (`<= 1,500 ml`)**, **Expandable Formula Explanation (`How it's calculated`)**, နှင့် **Idempotent `DemoDataSeeder`** အဖြစ် ပြင်ဆင်အဆင့်မြှင့်တင်ခြင်းဖြစ်သည်။

## 2. အဓိက ပြင်ဆင်ချက်များ
- **Safe Hydration Cap**: `min(1500, (todayStandardDrinks * 250).round())` ဖြင့် cap လုပ်ထားသဖြင့် `5553 ml` ကဲ့သို့ အန္တရာယ်ရှိနိုင်သော ဂဏန်းမျိုး လုံးဝ မထွက်တော့ပါ။
- **Dynamic `Today | 7-Day` Toggle**:
  - `Today`: ယနေ့ Alcohol (`g`), Sleep (`Xh Ym`), Heart Rate (`bpm`), Safe Hydration Pacing နှင့် ယနေ့ data အပေါ်အခြေခံသော dynamic ရှင်းလင်းချက်။
  - `7-Day`: ၇ ရက်စာ Total Alcohol, Alcohol-Free Days (`X/7d`), Weekly Avg Sleep + 18h Drinking vs. Alcohol-Free comparison, Weekly Avg Heart Rate + Resting vs. Post-Drink comparison နှင့် Weekly dynamic ရှင်းလင်းချက်။
- **Expandable Formula Explanation**: Card ထဲတွင် `How it's calculated` ကို နှိပ်၍ formula အားလုံးကို ပွင့်လင်းမြင်သာစွာ ကြည့်ရှုနိုင်သည်။
- **Idempotent Demo Data Seeder**: Deterministic UUID များ သုံးထားသဖြင့် `Load 7-Day Demo Data` ကို ထပ်ခါတလဲလဲ နှိပ်သော်လည်း record များ မပွားတော့ပါ။

## 3. Verification Commands
```powershell
docker compose --profile tools run --rm flutter sh -c "flutter analyze --fatal-infos && flutter test"
```
