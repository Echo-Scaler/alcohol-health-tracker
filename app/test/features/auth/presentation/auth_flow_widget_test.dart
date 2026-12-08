import 'package:alcohol_health_app/app.dart';
import 'package:alcohol_health_app/core/network/dio_client.dart';
import 'package:alcohol_health_app/core/storage/secure_token_storage.dart';
import 'package:alcohol_health_app/features/drink_log/data/drink_log_local_store.dart';
import 'package:alcohol_health_app/features/heart_rate/data/heart_rate_local_store.dart';
import 'package:alcohol_health_app/features/sleep/data/sleep_local_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/auth_test_fakes.dart';
import '../../../helpers/drink_log_test_fakes.dart';
import '../../../helpers/health_test_fakes.dart';

void main() {
  Widget buildTestApp({
    required InMemoryTokenStorage tokenStorage,
    required FakeHttpClientAdapter adapter,
  }) {
    return ProviderScope(
      overrides: [
        tokenStorageProvider.overrideWithValue(tokenStorage),
        drinkLogLocalStoreProvider.overrideWithValue(
          InMemoryDrinkLogLocalStore(),
        ),
        sleepLocalStoreProvider.overrideWithValue(InMemorySleepLocalStore()),
        heartRateLocalStoreProvider.overrideWithValue(
          InMemoryHeartRateLocalStore(),
        ),
      ],
      child: _AdapterBootstrap(
        adapter: adapter,
        child: const AlcoholHealthApp(),
      ),
    );
  }

  group('Flutter Auth Flow & GoRouter Redirects', () {
    testWidgets('redirects unauthenticated launch to LoginScreen and validates form',
        (tester) async {
      final tokenStorage = InMemoryTokenStorage();
      final adapter = FakeHttpClientAdapter((_) {
        fail('API should not be called on empty form validation.');
      });

      await tester.pumpWidget(
        buildTestApp(tokenStorage: tokenStorage, adapter: adapter),
      );
      await tester.pumpAndSettle();

      expect(find.text('Welcome back'), findsOneWidget);

      await tester.tap(find.byKey(const Key('login_submit_button')));
      await tester.pumpAndSettle();

      expect(find.text('Please enter your email address.'), findsOneWidget);
      expect(find.text('Please enter your password.'), findsOneWidget);
    });

    testWidgets('login redirects to Home placeholder and Sign Out returns to Login',
        (tester) async {
      final tokenStorage = InMemoryTokenStorage();
      final adapter = FakeHttpClientAdapter((options) {
        if (options.path == '/auth/login') {
          return (
            statusCode: 200,
            body: {
              'token': '1|live-token',
              'token_type': 'Bearer',
              'user': {
                'id': 1,
                'name': 'Mya Mya',
                'email': 'mya@example.com',
                'timezone': 'Asia/Yangon',
                'standard_drink_g': null,
                'effective_standard_drink_g': 10.0,
              },
            },
          );
        }
        if (options.path == '/auth/logout') {
          return (
            statusCode: 200,
            body: {'message': 'Logged out successfully.'},
          );
        }
        return (statusCode: 404, body: {'message': 'Not found'});
      });

      await tester.pumpWidget(
        buildTestApp(tokenStorage: tokenStorage, adapter: adapter),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('login_email_field')),
        'mya@example.com',
      );
      await tester.enterText(
        find.byKey(const Key('login_password_field')),
        'Password123',
      );
      await tester.tap(find.byKey(const Key('login_submit_button')));
      await tester.pumpAndSettle();

      expect(find.text('Hello, Mya Mya'), findsOneWidget);
      expect(find.text("Today's Pure Alcohol"), findsOneWidget);
      expect(await tokenStorage.readToken(), '1|live-token');

      await tester.tap(find.byKey(const Key('sign_out_icon_button')));
      await tester.pumpAndSettle();

      expect(find.text('Welcome back'), findsOneWidget);
      expect(await tokenStorage.readToken(), isNull);
    });

    testWidgets('register screen creates account and redirects to Home',
        (tester) async {
      final tokenStorage = InMemoryTokenStorage();
      final adapter = FakeHttpClientAdapter((options) {
        expect(options.path, '/auth/register');
        return (
          statusCode: 201,
          body: {
            'token': '2|new-user-token',
            'token_type': 'Bearer',
            'user': {
              'id': 2,
              'name': 'Kyaw Zaw',
              'email': 'kyaw@example.com',
              'timezone': 'UTC',
              'standard_drink_g': null,
              'effective_standard_drink_g': 10.0,
            },
          },
        );
      });

      await tester.pumpWidget(
        buildTestApp(tokenStorage: tokenStorage, adapter: adapter),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('go_to_register_button')));
      await tester.pumpAndSettle();

      expect(find.text('Create account'), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('register_name_field')),
        'Kyaw Zaw',
      );
      await tester.enterText(
        find.byKey(const Key('register_email_field')),
        'kyaw@example.com',
      );
      await tester.enterText(
        find.byKey(const Key('register_password_field')),
        'SecurePass99',
      );
      await tester.enterText(
        find.byKey(const Key('register_confirm_password_field')),
        'SecurePass99',
      );

      await tester.ensureVisible(
        find.byKey(const Key('register_submit_button')),
      );
      await tester.tap(find.byKey(const Key('register_submit_button')));
      await tester.pumpAndSettle();

      expect(find.text('Hello, Kyaw Zaw'), findsOneWidget);
      expect(await tokenStorage.readToken(), '2|new-user-token');
    });

    testWidgets('shows inline AuthErrorBanner when server rejects credentials',
        (tester) async {
      final tokenStorage = InMemoryTokenStorage();
      final adapter = FakeHttpClientAdapter((_) {
        return (
          statusCode: 422,
          body: {
            'message': 'The provided credentials are incorrect.',
            'errors': {
              'email': ['The provided credentials are incorrect.'],
            },
          },
        );
      });

      await tester.pumpWidget(
        buildTestApp(tokenStorage: tokenStorage, adapter: adapter),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('login_email_field')),
        'wrong@example.com',
      );
      await tester.enterText(
        find.byKey(const Key('login_password_field')),
        'WrongPass123',
      );
      await tester.tap(find.byKey(const Key('login_submit_button')));
      await tester.pumpAndSettle();

      expect(
        find.text('The provided credentials are incorrect.'),
        findsAtLeastNWidgets(1),
      );
    });
  });
}

class _AdapterBootstrap extends ConsumerWidget {
  const _AdapterBootstrap({
    required this.adapter,
    required this.child,
  });

  final FakeHttpClientAdapter adapter;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.read(dioProvider).httpClientAdapter = adapter;
    return child;
  }
}
