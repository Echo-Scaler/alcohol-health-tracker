import 'package:alcohol_health_app/app.dart';
import 'package:alcohol_health_app/core/database/app_database.dart';
import 'package:alcohol_health_app/core/network/dio_client.dart';
import 'package:alcohol_health_app/core/storage/secure_token_storage.dart';
import 'package:alcohol_health_app/core/theme/theme_mode_controller.dart';
import 'package:alcohol_health_app/features/drink_log/data/drink_log_local_store.dart';
import 'package:alcohol_health_app/features/drink_log/domain/drink_log.dart';
import 'package:alcohol_health_app/features/heart_rate/data/heart_rate_local_store.dart';
import 'package:alcohol_health_app/features/sleep/data/sleep_local_store.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/auth_test_fakes.dart';
import '../../../helpers/drink_log_test_fakes.dart';
import '../../../helpers/health_test_fakes.dart';

class _FakeThemeStore implements ThemePreferenceStore {
  @override
  Future<ThemeMode?> readThemeMode() async => ThemeMode.system;

  @override
  Future<void> saveThemeMode(ThemeMode mode) async {}
}

class _SpyLocalDataClearer implements LocalDataClearer {
  bool cleared = false;

  @override
  Future<void> clearAllHealthData() async {
    cleared = true;
  }
}

void main() {
  testWidgets(
      'exports JSON/CSV and handles password-confirmed account deletion with local wipe',
      (tester) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final nowUtc = DateTime.now().toUtc();
    final localClearer = _SpyLocalDataClearer();
    final tokenStorage = InMemoryTokenStorage('valid-token');
    final drinkStore = InMemoryDrinkLogLocalStore([
      DrinkLog(
        id: 'd-export-1',
        drinkName: 'Export Beer',
        category: 'beer',
        volumeMl: 350,
        abvPercent: 5.0,
        pureAlcoholGrams: 13.81,
        consumedAt: nowUtc,
        syncStatus: 'synced',
        isDeleted: false,
        createdAt: nowUtc,
        updatedAt: nowUtc,
      ),
    ]);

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
      if (options.method == 'DELETE' && options.path == '/auth/account') {
        final body = options.data as Map<dynamic, dynamic>;
        if (body['current_password'] != 'CorrectPass123') {
          return (
            statusCode: 422,
            body: {
              'message': 'Validation failed.',
              'errors': {
                'current_password': ['The provided password is incorrect.'],
              },
            },
          );
        }
        return (
          statusCode: 200,
          body: {
            'message': 'Account and personal health data permanently deleted.',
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
          themePreferenceStoreProvider.overrideWithValue(_FakeThemeStore()),
          localDataClearerProvider.overrideWithValue(localClearer),
          drinkLogLocalStoreProvider.overrideWithValue(drinkStore),
          sleepLocalStoreProvider.overrideWithValue(InMemorySleepLocalStore()),
          heartRateLocalStoreProvider
              .overrideWithValue(InMemoryHeartRateLocalStore()),
        ],
        child: const AlcoholHealthApp(),
      ),
    );
    await tester.pumpAndSettle();

    // Navigate to Profile tab
    await tester.tap(find.byKey(const Key('nav_tab_profile')));
    await tester.pumpAndSettle();

    // 1. Open Data Export Sheet and toggle JSON -> CSV
    final exportBtn = find.byKey(const Key('profile_export_data_button'));
    await tester.ensureVisible(exportBtn);
    await tester.tap(exportBtn);
    await tester.pumpAndSettle();

    expect(find.text('Export Personal Data'), findsOneWidget);
    final previewJson = tester.widget<SelectableText>(
      find.byKey(const Key('export_preview_text')),
    );
    expect(previewJson.data, contains('Export Beer'));

    await tester.tap(find.text('CSV'));
    await tester.pumpAndSettle();
    final previewCsv = tester.widget<SelectableText>(
      find.byKey(const Key('export_preview_text')),
    );
    expect(previewCsv.data, contains('type,id,timestamp_utc'));

    // Close export sheet
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();

    // 2. Open Delete Account Dialog -> Wrong password shows inline error
    final deleteBtn = find.byKey(const Key('profile_delete_account_button'));
    await tester.ensureVisible(deleteBtn);
    await tester.tap(deleteBtn);
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('delete_account_password_field')),
      'WrongPass',
    );
    await tester.tap(find.byKey(const Key('delete_account_confirm_button')));
    await tester.pumpAndSettle();

    expect(find.text('The provided password is incorrect.'), findsOneWidget);
    expect(localClearer.cleared, isFalse);

    // 3. Enter correct password -> deletes account, wipes local DB & redirects to Sign In
    await tester.enterText(
      find.byKey(const Key('delete_account_password_field')),
      'CorrectPass123',
    );
    await tester.tap(find.byKey(const Key('delete_account_confirm_button')));
    await tester.pumpAndSettle();

    expect(localClearer.cleared, isTrue);
    expect(await tokenStorage.readToken(), isNull);
    expect(find.text('Sign In'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
