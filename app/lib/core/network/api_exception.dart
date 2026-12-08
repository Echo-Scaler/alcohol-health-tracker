import 'package:dio/dio.dart';

/// Structured exception raised by API calls so UI layers can render clear,
/// actionable error messages without silent catches.
class ApiException implements Exception {
  const ApiException({
    required this.message,
    this.statusCode,
    this.fieldErrors = const {},
  });

  final String message;
  final int? statusCode;
  final Map<String, List<String>> fieldErrors;

  bool get isUnauthorized => statusCode == 401;
  bool get isValidationError => statusCode == 422;
  bool get isRateLimited => statusCode == 429;

  String? firstFieldError(String field) {
    final errors = fieldErrors[field];
    if (errors == null || errors.isEmpty) {
      return null;
    }
    return errors.first;
  }

  factory ApiException.fromDioException(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return const ApiException(
          message: 'The request timed out. Please check your connection and try again.',
        );
      case DioExceptionType.connectionError:
        return const ApiException(
          message: 'Unable to reach the server. Please check your internet connection.',
        );
      case DioExceptionType.cancel:
        return const ApiException(
          message: 'The request was cancelled.',
        );
      case DioExceptionType.badCertificate:
        return const ApiException(
          message: 'Secure connection could not be verified.',
        );
      case DioExceptionType.badResponse:
        return _fromResponse(error.response);
      case DioExceptionType.unknown:
        return const ApiException(
          message: 'An unexpected network error occurred. Please try again.',
        );
    }
  }

  static ApiException _fromResponse(Response<dynamic>? response) {
    final statusCode = response?.statusCode;
    final data = response?.data;

    if (statusCode == 401) {
      return const ApiException(
        message: 'Your session has expired. Please sign in again.',
        statusCode: 401,
      );
    }

    if (statusCode == 429) {
      return const ApiException(
        message: 'Too many attempts. Please wait a minute and try again.',
        statusCode: 429,
      );
    }

    String message = 'Something went wrong. Please try again.';
    final parsedFieldErrors = <String, List<String>>{};

    if (data is Map<String, dynamic>) {
      final rawMessage = data['message'];
      if (rawMessage is String && rawMessage.trim().isNotEmpty) {
        message = rawMessage.trim();
      }

      final rawErrors = data['errors'];
      if (rawErrors is Map) {
        for (final entry in rawErrors.entries) {
          final key = entry.key.toString();
          final value = entry.value;
          if (value is List) {
            final messages = value.map((e) => e.toString()).toList();
            if (messages.isNotEmpty) {
              parsedFieldErrors[key] = messages;
            }
          }
        }
      }
    }

    if (statusCode == 422 && parsedFieldErrors.isNotEmpty) {
      final firstList = parsedFieldErrors.values.first;
      if (firstList.isNotEmpty) {
        message = firstList.first;
      }
    }

    return ApiException(
      message: message,
      statusCode: statusCode,
      fieldErrors: parsedFieldErrors,
    );
  }

  @override
  String toString() => 'ApiException($statusCode): $message';
}
