import 'dart:async';

import 'package:alcohol_health_app/core/network/api_exception.dart';
import 'package:alcohol_health_app/core/network/dio_client.dart';
import 'package:alcohol_health_app/features/auth/data/auth_repository.dart';
import 'package:alcohol_health_app/features/auth/domain/auth_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AuthController extends Notifier<AuthState> {
  bool _hasInitialized = false;

  @override
  AuthState build() {
    ref.listen<int>(unauthorizedSignalProvider, (previous, next) {
      if (previous != null && next > previous) {
        handleUnauthorized();
      }
    });

    if (!_hasInitialized) {
      _hasInitialized = true;
      unawaited(Future<void>.microtask(restoreSession));
    }

    return const AuthState.checking();
  }

  Future<void> restoreSession() async {
    try {
      final user = await ref.read(authRepositoryProvider).restoreSession();
      if (!ref.mounted) {
        return;
      }
      if (user != null) {
        state = AuthState.authenticated(user);
      } else {
        state = const AuthState.unauthenticated();
      }
    } on ApiException catch (error) {
      if (!ref.mounted) {
        return;
      }
      state = AuthState.unauthenticated(errorMessage: error.message);
    } catch (_) {
      if (!ref.mounted) {
        return;
      }
      state = const AuthState.unauthenticated(
        errorMessage: 'Unable to verify your session. Please sign in again.',
      );
    }
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    state = state.copyWith(isSubmitting: true, clearError: true);

    try {
      final user = await ref.read(authRepositoryProvider).login(
            email: email,
            password: password,
          );
      if (!ref.mounted) {
        return false;
      }
      state = AuthState.authenticated(user);
      return true;
    } on ApiException catch (error) {
      if (!ref.mounted) {
        return false;
      }
      state = AuthState.unauthenticated(
        errorMessage: error.message,
        fieldErrors: error.fieldErrors,
      );
      return false;
    } catch (_) {
      if (!ref.mounted) {
        return false;
      }
      state = const AuthState.unauthenticated(
        errorMessage: 'Sign in failed unexpectedly. Please try again.',
      );
      return false;
    }
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    state = state.copyWith(isSubmitting: true, clearError: true);

    try {
      final user = await ref.read(authRepositoryProvider).register(
            name: name,
            email: email,
            password: password,
            passwordConfirmation: passwordConfirmation,
          );
      if (!ref.mounted) {
        return false;
      }
      state = AuthState.authenticated(user);
      return true;
    } on ApiException catch (error) {
      if (!ref.mounted) {
        return false;
      }
      state = AuthState.unauthenticated(
        errorMessage: error.message,
        fieldErrors: error.fieldErrors,
      );
      return false;
    } catch (_) {
      if (!ref.mounted) {
        return false;
      }
      state = const AuthState.unauthenticated(
        errorMessage: 'Account creation failed unexpectedly. Please try again.',
      );
      return false;
    }
  }

  Future<void> logout() async {
    state = state.copyWith(isSubmitting: true, clearError: true);

    try {
      await ref.read(authRepositoryProvider).logout();
      if (!ref.mounted) {
        return;
      }
      state = const AuthState.unauthenticated();
    } on ApiException catch (error) {
      if (!ref.mounted) {
        return;
      }
      state = AuthState.unauthenticated(errorMessage: error.message);
    } catch (_) {
      if (!ref.mounted) {
        return;
      }
      state = const AuthState.unauthenticated();
    }
  }

  void handleUnauthorized() {
    if (state.status == AuthStatus.unauthenticated &&
        state.errorMessage != null) {
      return;
    }
    state = const AuthState.unauthenticated(
      errorMessage: 'Your session has expired. Please sign in again.',
    );
  }

  void clearErrors() {
    if (state.errorMessage != null || state.fieldErrors.isNotEmpty) {
      state = state.copyWith(clearError: true);
    }
  }
}

final authControllerProvider = NotifierProvider<AuthController, AuthState>(
  AuthController.new,
);
