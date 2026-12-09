import 'package:alcohol_health_app/app.dart';
import 'package:alcohol_health_app/core/network/dio_client.dart';
import 'package:alcohol_health_app/core/storage/secure_token_storage.dart';
import 'package:alcohol_health_app/core/theme/theme_mode_controller.dart';
import 'package:alcohol_health_app/features/drink_log/data/drink_log_local_store.dart';
import 'package:alcohol_health_app/features/heart_rate/data/heart_rate_local_store.dart';
import 'package:alcohol_health_app/features/sleep/data/sleep_local_store.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/auth_test_fakes.dart';
import '../../../helpers/drink_log_test_fakes.dart';
import '../../../helpers/health_test_fakes.dart';

class _InMemoryThemeStore implements ThemePreferenceStore {
  ThemeMode? saved;

  @override
  Future<ThemeMode?> readThemeMode() async => saved;

  @override
  Future<void> saveThemeMode(ThemeMode mode) async {
    saved = mode;
  }
}

void main() {
  testWidgets(
      'navigates to Profile tab, saves US 14g standard drink preset, and switches theme on 360x780',
      (tester) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    Map<String, dynamic>? capturedPatchBody;
    final themeStore = _InMemoryThemeStore();
    final tokenStorage = InMemoryTokenStorage('valid-token');
    final adapter = FakeHttpClientAdapter((options) {
      if (options.method == 'GET' && options.path == '/auth/me') {
        return (
          statusCode: 200,
          body: {
            'user': {
              'id': 1,
              'name': 'Aung',
              'email': 'aung@example.com',
              'timezone': 'UTC',
              'standard_drink_g': null,
              'effective_standard_drink_g': 10.0,
            },
          },
        );
      }
      if (options.method == 'PATCH' && options.path == '/auth/preferences') {
        capturedPatchBody = Map<String, dynamic>.from(
          options.data as Map<dynamic, dynamic>,
        );
        return (
          statusCode: 200,
          body: {
            'user': {
              'id': 1,
              'name': capturedPatchBody!['name'],
              'email': 'aung@example.com',
              'timezone': capturedPatchBody!['timezone'],
              'standard_drink_g': capturedPatchBody!['standard_drink_g'],
              'effective_standard_drink_g':
                  capturedPatchBody!['standard_drink_g'] ?? 10.0,
            },
          },
        );
      }
      return (statusCode: 200, body: {'data': <Object>[]});
    });

    final dio = Dio(BaseOptions(baseUrl: 'https://test.local/api/v1'))
      ..httpClientAdapter = adapter;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          tokenStorageProvider.overrideWithValue(tokenStorage),
          dioProvider.overrideWithValue(dio),
          themePreferenceStoreProvider.overrideWithValue(themeStore),
          drinkLogLocalStoreProvider
              .overrideWithValue(InMemoryDrinkLogLocalStore()),
          sleepLocalStoreProvider.overrideWithValue(InMemorySleepLocalStore()),
          heartRateLocalStoreProvider
              .overrideWithValue(InMemoryHeartRateLocalStore()),
        ],
        child: const AlcoholHealthApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('nav_tab_profile')), findsOneWidget);
    await tester.tap(find.byKey(const Key('nav_tab_profile')));
    await tester.pumpAndSettle();

    expect(find.text('Profile & Settings'), findsOneWidget);
    expect(find.text('Active unit: 1 std drink = 10.0 g'), findsOneWidget);

    // Select US (14g) preset and save preferences
    final usChip = find.byKey(const Key('std_drink_preset_us'));
    await tester.ensureVisible(usChip);
    await tester.tap(usChip);
    await tester.pumpAndSettle();

    final saveBtn = find.byKey(const Key('save_preferences_button'));
    await tester.ensureVisible(saveBtn);
    await tester.tap(saveBtn);
    await tester.pumpAndSettle();

    expect(capturedPatchBody?['standard_drink_g'], 14.0);
    expect(find.text('Preferences saved.'), findsOneWidget);
    expect(find.text('Active unit: 1 std drink = 14.0 g'), findsOneWidget);

    // Switch Appearance to Dark
    final darkLabel = find.text('Dark');
    await tester.ensureVisible(darkLabel);
    await tester.tap(darkLabel);
    await tester.pumpAndSettle();

    expect(themeStore.saved, ThemeMode.dark);
    expect(tester.takeException(), isNull);
  });
}
