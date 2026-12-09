import 'package:alcohol_health_app/core/network/api_exception.dart';
import 'package:alcohol_health_app/core/network/dio_client.dart';
import 'package:alcohol_health_app/core/storage/secure_token_storage.dart';
import 'package:alcohol_health_app/features/auth/domain/auth_user.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AuthRepository {
  AuthRepository({
    required this.dio,
    required this.tokenStorage,
  });

  final Dio dio;
  final TokenStorage tokenStorage;

  String get _deviceName {
    switch (defaultTargetPlatform) {
      case TargetPlatform.iOS:
        return 'iOS App';
      case TargetPlatform.android:
        return 'Android App';
      case TargetPlatform.macOS:
        return 'macOS App';
      case TargetPlatform.windows:
        return 'Windows App';
      case TargetPlatform.linux:
        return 'Linux App';
      case TargetPlatform.fuchsia:
        return 'Fuchsia App';
    }
  }

  /// Checks whether a stored Sanctum token is still valid via `/auth/me`.
  /// Returns `null` if no token exists or if the token was rejected (`401`).
  Future<AuthUser?> restoreSession() async {
    final token = await tokenStorage.readToken();
    if (token == null || token.isEmpty) {
      return null;
    }

    try {
      final response = await dio.get<Map<String, dynamic>>('/auth/me');
      final body = response.data;
      final userJson = body?['user'];
      if (userJson is! Map<String, dynamic>) {
        throw const ApiException(message: 'Unexpected user profile response.');
      }
      return AuthUser.fromJson(userJson);
    } on DioException catch (error) {
      final apiError = ApiException.fromDioException(error);
      if (apiError.isUnauthorized) {
        await tokenStorage.deleteToken();
        return null;
      }
      throw apiError;
    }
  }

  Future<AuthUser> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await dio.post<Map<String, dynamic>>(
        '/auth/login',
        data: {
          'email': email.trim(),
          'password': password,
          'device_name': _deviceName,
        },
      );
      return _persistAuthResponse(response.data);
    } on DioException catch (error) {
      throw ApiException.fromDioException(error);
    }
  }

  Future<AuthUser> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    try {
      final response = await dio.post<Map<String, dynamic>>(
        '/auth/register',
        data: {
          'name': name.trim(),
          'email': email.trim(),
          'password': password,
          'password_confirmation': passwordConfirmation,
          'device_name': _deviceName,
        },
      );
      return _persistAuthResponse(response.data);
    } on DioException catch (error) {
      throw ApiException.fromDioException(error);
    }
  }

  Future<AuthUser> updatePreferences({
    required String name,
    required String timezone,
    required double? standardDrinkG,
    int? age,
    bool includeAge = false,
  }) async {
    try {
      final payload = <String, Object?>{
        'name': name.trim(),
        'timezone': timezone.trim(),
        'standard_drink_g': standardDrinkG,
      };
      if (includeAge) {
        payload['age'] = age;
      }
      final response = await dio.patch<Map<String, dynamic>>(
        '/auth/preferences',
        data: payload,
      );
      final userJson = response.data?['user'];
      if (userJson is! Map<String, dynamic>) {
        throw const ApiException(message: 'Unexpected user profile response.');
      }
      return AuthUser.fromJson(userJson);
    } on DioException catch (error) {
      throw ApiException.fromDioException(error);
    }
  }

  Future<AuthUser> uploadAvatar({
    required Uint8List bytes,
    required String filename,
  }) async {
    try {
      final formData = FormData.fromMap({
        'avatar': MultipartFile.fromBytes(bytes, filename: filename),
      });
      final response = await dio.post<Map<String, dynamic>>(
        '/profile/avatar',
        data: formData,
      );
      final userJson = response.data?['user'];
      if (userJson is! Map<String, dynamic>) {
        throw const ApiException(message: 'Unexpected user profile response.');
      }
      return AuthUser.fromJson(userJson);
    } on DioException catch (error) {
      throw ApiException.fromDioException(error);
    }
  }

  Future<AuthUser> deleteAvatar() async {
    try {
      final response = await dio.delete<Map<String, dynamic>>(
        '/profile/avatar',
      );
      final userJson = response.data?['user'];
      if (userJson is! Map<String, dynamic>) {
        throw const ApiException(message: 'Unexpected user profile response.');
      }
      return AuthUser.fromJson(userJson);
    } on DioException catch (error) {
      throw ApiException.fromDioException(error);
    }
  }

  Future<void> deleteAccount({
    required String currentPassword,
  }) async {
    try {
      await dio.delete<Map<String, dynamic>>(
        '/auth/account',
        data: {
          'current_password': currentPassword,
        },
      );
      await tokenStorage.deleteToken();
    } on DioException catch (error) {
      throw ApiException.fromDioException(error);
    }
  }

  /// Revokes the active device token on the server and always clears local
  /// secure storage so the device is signed out cleanly.
  Future<void> logout() async {
    try {
      await dio.post<Map<String, dynamic>>('/auth/logout');
    } on DioException catch (error) {
      final apiError = ApiException.fromDioException(error);
      if (!apiError.isUnauthorized) {
        throw apiError;
      }
    } finally {
      await tokenStorage.deleteToken();
    }
  }

  Future<AuthUser> _persistAuthResponse(Map<String, dynamic>? body) async {
    final token = body?['token'];
    final userJson = body?['user'];

    if (token is! String || token.isEmpty || userJson is! Map<String, dynamic>) {
      throw const ApiException(
        message: 'Unexpected authentication response from server.',
      );
    }

    await tokenStorage.saveToken(token);
    return AuthUser.fromJson(userJson);
  }
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(
    dio: ref.watch(dioProvider),
    tokenStorage: ref.watch(tokenStorageProvider),
  );
});
