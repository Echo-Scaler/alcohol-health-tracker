import 'package:alcohol_health_app/core/config/app_env.dart';
import 'package:alcohol_health_app/core/storage/secure_token_storage.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Incremented whenever a protected API call receives HTTP 401 so auth state
/// can immediately clear the session without creating circular providers.
class UnauthorizedSignalNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void notifyUnauthorized() {
    state = state + 1;
  }
}

final unauthorizedSignalProvider =
    NotifierProvider<UnauthorizedSignalNotifier, int>(
  UnauthorizedSignalNotifier.new,
);

/// Configured Dio HTTP client for all Laravel REST API v1 communication.
///
/// Never logs tokens, passwords, or health payloads.
final dioProvider = Provider<Dio>((ref) {
  final tokenStorage = ref.watch(tokenStorageProvider);

  final dio = Dio(
    BaseOptions(
      baseUrl: AppEnv.apiBaseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      sendTimeout: const Duration(seconds: 15),
      headers: const {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
    ),
  );

  dio.interceptors.add(
    QueuedInterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await tokenStorage.readToken();
        if (token != null && token.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
      onError: (error, handler) async {
        final statusCode = error.response?.statusCode;
        final path = error.requestOptions.path;
        final isPublicAuthEndpoint =
            path.endsWith('/auth/login') || path.endsWith('/auth/register');

        if (statusCode == 401 && !isPublicAuthEndpoint) {
          await tokenStorage.deleteToken();
          ref.read(unauthorizedSignalProvider.notifier).notifyUnauthorized();
        }
        handler.next(error);
      },
    ),
  );

  return dio;
});
