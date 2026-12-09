/// Lightweight reactive localization dictionary for English (en), Burmese (my),
/// and Japanese (ja). Keeps UI copy non-judgmental and clear.
class AppStrings {
  const AppStrings(this.localeCode);

  final String localeCode;

  static const List<({String code, String label})> supported = [
    (code: 'en', label: 'English'),
    (code: 'my', label: 'မြန်မာ'),
    (code: 'ja', label: '日本語'),
  ];

  String _pick({required String en, required String my, required String ja}) {
    switch (localeCode) {
      case 'my':
        return my;
      case 'ja':
        return ja;
      default:
        return en;
    }
  }

  String get profileTitle => _pick(
        en: 'Profile & Settings',
        my: 'ပရိုဖိုင်နှင့် ဆက်တင်များ',
        ja: 'プロフィールと設定',
      );

  String get profileSubtitle => _pick(
        en: 'Account, Units & Appearance',
        my: 'အကောင့်၊ ယူနစ်နှင့် အပြင်အဆင်',
        ja: 'アカウント・単位・外観',
      );

  String get smartRemindersTitle => _pick(
        en: 'Smart Reminders',
        my: 'သတိပေးချက်များ (Reminders)',
        ja: 'スマートリマインダー',
      );

  String get smartRemindersSubtitle => _pick(
        en: 'Choose reminder types and custom times',
        my: 'သတိပေးချက်အမျိုးအစားနှင့် အချိန်ကို ရွေးချယ်ပါ',
        ja: '通知の種類と時刻をカスタマイズ',
      );

  String get dailyCheckInReminder => _pick(
        en: 'Daily Check-in Reminder',
        my: 'နေ့စဉ် စိတ်အခြေအနေ မှတ်တမ်း သတိပေးချက်',
        ja: '毎日のチェックイン通知',
      );

  String get waterReminder => _pick(
        en: 'Water / Hydration Reminder',
        my: 'ရေသောက်ရန် သတိပေးချက်',
        ja: '水分補給リマインダー',
      );

  String get sleepReminder => _pick(
        en: 'Sleep Tracking Reminder',
        my: 'အိပ်ချိန်မှတ်တမ်း သတိပေးချက်',
        ja: '睡眠記録リマインダー',
      );

  String get goalProgressReminder => _pick(
        en: 'Goal Progress Notification',
        my: 'ရည်မှန်းချက် တိုးတက်မှု အသိပေးချက်',
        ja: '目標進捗の通知',
      );

  String get languageTitle => _pick(
        en: 'Language',
        my: 'ဘာသာစကား (Language)',
        ja: '表示言語',
      );

  String get privacyConsentTitle => _pick(
        en: 'Privacy & Consent',
        my: 'ကိုယ်ရေးလုံခြုံမှုနှင့် သဘောတူညီချက်',
        ja: 'プライバシーと同意',
      );

  String get privacyConsentBody => _pick(
        en: 'Your logs are personal self-tracking records — never medical advice or diagnosis. Data is scoped strictly to your account.',
        my: 'သင့်မှတ်တမ်းများသည် ကိုယ်ပိုင်ကျန်းမာရေးခြေရာခံရန်သာဖြစ်ပြီး ဆေးဘက်ဆိုင်ရာရောဂါရှာဖွေမှုမဟုတ်ပါ။',
        ja: '記録は個人のセルフケア用であり、医療診断ではありません。データは本人のアカウントのみに紐づきます。',
      );

  String get acceptConsentButton => _pick(
        en: 'Confirm Privacy Consent',
        my: 'သဘောတူညီချက် အတည်ပြုမည်',
        ja: 'プライバシー同意を確定',
      );

  String get biometricLockTitle => _pick(
        en: 'Biometric App Lock',
        my: 'Biometric လုံခြုံရေးသော့',
        ja: '生体認証アプリロック',
      );

  String get biometricLockSubtitle => _pick(
        en: 'Require Face ID, Touch ID, or device unlock on resume',
        my: 'App ပြန်ဖွင့်တိုင်း Face ID / လက်ဗွေဖြင့် လုံခြုံစေမည်',
        ja: '再開時にFace ID・指紋認証でロック解除',
      );

  String get lockNowButton => _pick(
        en: 'Lock Now',
        my: 'ယခု Lock ချမည်',
        ja: '今すぐロック',
      );

  String get unlockScreenTitle => _pick(
        en: 'App Locked',
        my: 'App ကို Lock ချထားပါသည်',
        ja: 'ロック中',
      );

  String get unlockButton => _pick(
        en: 'Unlock',
        my: 'ဖွင့်မည် (Unlock)',
        ja: 'ロック解除',
      );
}
