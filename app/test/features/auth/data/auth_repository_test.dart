import 'package:alcohol_health_app/core/network/api_exception.dart';
import 'package:alcohol_health_app/core/network/dio_client.dart';
import 'package:alcohol_health_app/core/storage/secure_token_storage.dart';
import 'package:alcohol_health_app/features/auth/data/auth_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/auth_test_fakes.dart';

void main() {
  group('AuthRepository', () {
    test('login persists Sanctum token in TokenStorage and returns AuthUser',
        () async {
      final tokenStorage = InMemoryTokenStorage();
      final adapter = FakeHttpClientAdapter((options) {
        expect(options.path, '/auth/login');
        expect(options.method, 'POST');
        return (
          statusCode: 200,
          body: {
            'token': '1|secret-sanctum-token',
            'token_type': 'Bearer',
            'user': {
              'id': 7,
              'name': 'Aung Kyaw',
              'email': 'aung@example.com',
              'timezone': 'Asia/Yangon',
              'standard_drink_g': null,
              'effective_standard_drink_g': 10.0,
              'created_at': '2026-12-08T01:00:00Z',
            },
          },
        );
      });

      final container = ProviderContainer(
        overrides: [
          tokenStorageProvider.overrideWithValue(tokenStorage),
        ],
      );
      addTearDown(container.dispose);

      final dio = container.read(dioProvider);
      dio.httpClientAdapter = adapter;

      final repo = container.read(authRepositoryProvider);
      final user = await repo.login(
        email: 'aung@example.com',
        password: 'Password123',
      );

      expect(user.id, 7);
      expect(user.name, 'Aung Kyaw');
      expect(user.effectiveStandardDrinkG, 10.0);
      expect(await tokenStorage.readToken(), '1|secret-sanctum-token');
    });

    test('restoreSession skips HTTP when no token is stored', () async {
      final tokenStorage = InMemoryTokenStorage();
      final adapter = FakeHttpClientAdapter((_) {
        fail('HTTP should not be called when token storage is empty.');
      });

      final container = ProviderContainer(
        overrides: [
          tokenStorageProvider.overrideWithValue(tokenStorage),
        ],
      );
      addTearDown(container.dispose);

      container.read(dioProvider).httpClientAdapter = adapter;

      final user = await container.read(authRepositoryProvider).restoreSession();
      expect(user, isNull);
      expect(adapter.capturedRequests, isEmpty);
    });

    test('restoreSession attaches Bearer token and clears storage on 401',
        () async {
      final tokenStorage = InMemoryTokenStorage('expired-token');
      final adapter = FakeHttpClientAdapter((options) {
        expect(options.path, '/auth/me');
        expect(options.headers['Authorization'], 'Bearer expired-token');
        return (
          statusCode: 401,
          body: {'message': 'Unauthenticated.'},
        );
      });

      final container = ProviderContainer(
        overrides: [
          tokenStorageProvider.overrideWithValue(tokenStorage),
        ],
      );
      addTearDown(container.dispose);

      container.read(dioProvider).httpClientAdapter = adapter;

      final user = await container.read(authRepositoryProvider).restoreSession();
      expect(user, isNull);
      expect(await tokenStorage.readToken(), isNull);
    });

    test('login maps 422 validation errors into typed ApiException', () async {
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

      final container = ProviderContainer(
        overrides: [
          tokenStorageProvider.overrideWithValue(tokenStorage),
        ],
      );
      addTearDown(container.dispose);

      container.read(dioProvider).httpClientAdapter = adapter;

      expect(
        () => container.read(authRepositoryProvider).login(
              email: 'bad@example.com',
              password: 'WrongPassword1',
            ),
        throwsA(
          isA<ApiException>()
              .having((e) => e.isValidationError, 'isValidationError', isTrue)
              .having(
                (e) => e.firstFieldError('email'),
                'email error',
                'The provided credentials are incorrect.',
              ),
        ),
      );
    });

    test('logout clears local token even when API returns 500', () async {
      final tokenStorage = InMemoryTokenStorage('valid-token');
      final adapter = FakeHttpClientAdapter((options) {
        expect(options.path, '/auth/logout');
        return (
          statusCode: 500,
          body: {'message': 'Server error'},
        );
      });

      final container = ProviderContainer(
        overrides: [
          tokenStorageProvider.overrideWithValue(tokenStorage),
        ],
      );
      addTearDown(container.dispose);

      container.read(dioProvider).httpClientAdapter = adapter;

      await expectLater(
        container.read(authRepositoryProvider).logout(),
        throwsA(isA<ApiException>()),
      );
      expect(await tokenStorage.readToken(), isNull);
    });
  });
}
