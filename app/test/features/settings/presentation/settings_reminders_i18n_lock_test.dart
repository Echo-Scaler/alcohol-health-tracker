import 'package:alcohol_health_app/core/theme/app_theme.dart';
import 'package:alcohol_health_app/features/profile/presentation/profile_screen.dart';
import 'package:alcohol_health_app/features/settings/data/biometric_auth_service.dart';
import 'package:alcohol_health_app/features/settings/data/settings_local_store.dart';
import 'package:alcohol_health_app/features/settings/presentation/widgets/app_lock_gate.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeBiometricService implements BiometricAuthService {
  int authCalls = 0;

  @override
  Future<bool> authenticate({required String localizedReason}) async {
    authCalls++;
    return true;
  }
}

void main() {
  testWidgets(
      'Profile settings: Language EN/MY/JA, Smart Reminders, Privacy Consent & Biometric Lock at 360x780',
      (tester) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final settingsStore = InMemorySettingsLocalStore();
    final fakeBio = _FakeBiometricService();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsLocalStoreProvider.overrideWithValue(settingsStore),
          biometricAuthServiceProvider.overrideWithValue(fakeBio),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          home: const AppLockGate(child: ProfileScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // 1. Switch Language EN -> MY -> JA and verify live title update
    expect(find.text('Profile & Settings'), findsOneWidget);

    final myChip = find.byKey(const Key('locale_chip_my'));
    await tester.ensureVisible(myChip);
    await tester.pumpAndSettle();
    await tester.tap(myChip);
    await tester.pumpAndSettle();
    expect(find.text('ပရိုဖိုင်နှင့် ဆက်တင်များ'), findsOneWidget);

    final jaChip = find.byKey(const Key('locale_chip_ja'));
    await tester.tap(jaChip);
    await tester.pumpAndSettle();
    expect(find.text('プロフィールと設定'), findsOneWidget);

    // Switch back to EN
    await tester.tap(find.byKey(const Key('locale_chip_en')));
    await tester.pumpAndSettle();

    // 2. Toggle Water Reminder
    final waterSwitch = find.byKey(const Key('reminder_water_switch'));
    await tester.ensureVisible(waterSwitch);
    await tester.pumpAndSettle();
    await tester.tap(waterSwitch);
    await tester.pumpAndSettle();
    expect(tester.widget<Switch>(waterSwitch).value, isTrue);

    // 3. Confirm Privacy Consent
    final consentBtn = find.byKey(const Key('confirm_privacy_consent_button'));
    await tester.ensureVisible(consentBtn);
    await tester.pumpAndSettle();
    await tester.tap(consentBtn);
    await tester.pumpAndSettle();
    expect(find.textContaining('Accepted (v2.0)'), findsOneWidget);

    // 4. Enable Biometric App Lock -> Lock Now -> Unlock via AppLockGate
    final bioSwitch = find.byKey(const Key('biometric_lock_switch'));
    await tester.ensureVisible(bioSwitch);
    await tester.pumpAndSettle();
    await tester.tap(bioSwitch);
    await tester.pumpAndSettle();

    final lockNowBtn = find.byKey(const Key('biometric_lock_now_button'));
    await tester.ensureVisible(lockNowBtn);
    await tester.pumpAndSettle();
    await tester.tap(lockNowBtn);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('app_lock_overlay')), findsOneWidget);

    await tester.tap(find.byKey(const Key('app_lock_unlock_button')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('app_lock_overlay')), findsNothing);
    expect(fakeBio.authCalls, 1);
    expect(tester.takeException(), isNull);
  });
}
