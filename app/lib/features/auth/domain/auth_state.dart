import 'package:alcohol_health_app/features/auth/domain/auth_user.dart';

enum AuthStatus {
  checking,
  authenticated,
  unauthenticated,
}

class AuthState {
  const AuthState({
    required this.status,
    this.user,
    this.isSubmitting = false,
    this.errorMessage,
    this.fieldErrors = const {},
  });

  const AuthState.checking()
      : status = AuthStatus.checking,
        user = null,
        isSubmitting = false,
        errorMessage = null,
        fieldErrors = const {};

  const AuthState.authenticated(AuthUser this.user)
      : status = AuthStatus.authenticated,
        isSubmitting = false,
        errorMessage = null,
        fieldErrors = const {};

  const AuthState.unauthenticated({
    this.errorMessage,
    this.fieldErrors = const {},
  })  : status = AuthStatus.unauthenticated,
        user = null,
        isSubmitting = false;

  final AuthStatus status;
  final AuthUser? user;
  final bool isSubmitting;
  final String? errorMessage;
  final Map<String, List<String>> fieldErrors;

  String? fieldError(String field) {
    final errors = fieldErrors[field];
    if (errors == null || errors.isEmpty) {
      return null;
    }
    return errors.first;
  }

  AuthState copyWith({
    AuthStatus? status,
    AuthUser? user,
    bool clearUser = false,
    bool? isSubmitting,
    String? errorMessage,
    bool clearError = false,
    Map<String, List<String>>? fieldErrors,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: clearUser ? null : (user ?? this.user),
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      fieldErrors: clearError ? const {} : (fieldErrors ?? this.fieldErrors),
    );
  }
}
