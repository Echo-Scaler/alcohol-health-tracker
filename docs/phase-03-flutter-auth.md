# Phase 03: Flutter Auth Flow (Riverpod, GoRouter, Dio & Secure Storage)

## 1. ရည်ရွယ်ချက် (Objective)
Phase 02 တွင် တည်ဆောက်ခဲ့သော Laravel Sanctum Auth API (`/api/v1/auth/*`) နှင့် ချိတ်ဆက်အသုံးပြုနိုင်မည့် **Flutter Authentication Architecture** နှင့် **Modern, Smooth, Clear iOS/Android Login & Register UI** ကို တည်ဆောက်ခြင်းဖြစ်သည်။

## 2. Architecture & Security Design
- **UI -> Riverpod -> Repository -> Dio / Secure Storage**:
  - UI screen များထဲတွင် HTTP call သို့မဟုတ် business logic လုံးဝ မထည့်ဘဲ `authControllerProvider` (`Notifier<AuthState>`) မှတစ်ဆင့်သာ ဆောင်ရွက်သည်။
- **Secure Token Storage (`flutter_secure_storage`)**:
  - `TokenStorage` interface နှင့် `SecureTokenStorage` ကို ခွဲထုတ်ထားပြီး Sanctum Bearer token ကို iOS Keychain / Android Keystore ထဲတွင်သာ သိမ်းဆည်းသည်။ (`SharedPreferences` / SQLite တွင် လုံးဝမသိမ်းပါ)။
- **Dio HTTP Client & Auth Interceptor (`dio_client.dart`)**:
  - Base URL ကို `AppEnv.apiBaseUrl` (`--dart-define=API_BASE_URL`) မှသာ ဖတ်ယူသည်။
  - `QueuedInterceptorsWrapper` ဖြင့် Request တိုင်းတွင် `Authorization: Bearer <token>` ကို ထည့်ပို့ပြီး Protected API မှ `401` ပြန်လာပါက stored token ကို အလိုအလျောက် ဖျက်ကာ `unauthorizedSignalProvider` မှတစ်ဆင့် Login Screen သို့ ပြန်ပို့သည်။
  - Token, password နှင့် health data များကို log လုံးဝ မထုတ်ပါ။
- **Typed Error Handling (`api_exception.dart`)**:
  - Silent catch လုံးဝမထားဘဲ `401`, `422` field validation errors, `429` rate limit, timeout, network error အားလုံးကို `ApiException` အဖြစ် ပြောင်း၍ UI တွင် ရှင်းလင်းစွာ ပြသသည်။
- **GoRouter Auth Guard (`app_router.dart`)**:
  - Cold start တွင် `/splash` မှတစ်ဆင့် `restoreSession()` (`/auth/me`) စစ်ဆေးပြီး Authenticated ဖြစ်ပါက `/home`၊ Unauthenticated ဖြစ်ပါက `/login` သို့ အလိုအလျောက် redirect လုပ်သည်။

## 3. UI/UX Highlights (iOS & Android)
- Calm Wellness Editorial surface hierarchy (`AppColors`, `AppTheme.inputDecorationTheme`), centered `ConstrainedBox(maxWidth: 420)` responsive layout။
- `>= 48dp` touch targets, `AutofillGroup`, password visibility toggle, inline validation + `AuthErrorBanner`, double-submit ကာကွယ်သော loading spinner button။

## 4. ပြင်ဆင်/ဖန်တီးခဲ့သော ဖိုင်များ (`app/` သီးသန့်)
- `app/lib/core/theme/app_theme.dart` — Input & OutlinedButton theme tokens
- `app/lib/core/storage/secure_token_storage.dart` — `TokenStorage` & `SecureTokenStorage`
- `app/lib/core/network/api_exception.dart` — Typed API error mapper
- `app/lib/core/network/dio_client.dart` — Dio client + Bearer token & 401 interceptor
- `app/lib/core/router/app_router.dart` — GoRouter routes & reactive auth redirect guard
- `app/lib/features/auth/domain/auth_user.dart` & `auth_state.dart` — Domain models
- `app/lib/features/auth/data/auth_repository.dart` — `/auth/register`, `/auth/login`, `/auth/me`, `/auth/logout` repository
- `app/lib/features/auth/presentation/auth_controller.dart` — Riverpod `AuthController`
- `app/lib/features/auth/presentation/widgets/auth_error_banner.dart` — Accessible inline error banner
- `app/lib/features/auth/presentation/login_screen.dart` & `register_screen.dart` — Auth screens
- `app/lib/features/auth/presentation/auth_home_placeholder_screen.dart` — Authenticated placeholder shell (Phase 04 တွင် Full Home Dashboard ဖြင့် အစားထိုးမည်)
- `app/lib/app.dart` — `MaterialApp.router` wiring
- `app/test/helpers/auth_test_fakes.dart`, `app/test/features/auth/data/auth_repository_test.dart`, `app/test/features/auth/presentation/auth_flow_widget_test.dart`, `app/test/widget_test.dart`

## 5. Verification Commands
```powershell
docker compose --profile tools run --rm flutter flutter analyze --fatal-infos
docker compose --profile tools run --rm flutter flutter test
```
