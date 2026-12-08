import 'package:alcohol_health_app/core/config/health_constants.dart';

/// Authenticated user profile returned by `/api/v1/auth/*`.
class AuthUser {
  const AuthUser({
    required this.id,
    required this.name,
    required this.email,
    required this.timezone,
    required this.effectiveStandardDrinkG,
    this.standardDrinkG,
    this.createdAt,
  });

  final int id;
  final String name;
  final String email;
  final String timezone;
  final double? standardDrinkG;
  final double effectiveStandardDrinkG;
  final DateTime? createdAt;

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    final rawStandardDrink = json['standard_drink_g'];
    final rawEffective = json['effective_standard_drink_g'];
    final rawCreatedAt = json['created_at'];

    return AuthUser(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      email: json['email'] as String,
      timezone: (json['timezone'] as String?) ?? 'UTC',
      standardDrinkG:
          rawStandardDrink is num ? rawStandardDrink.toDouble() : null,
      effectiveStandardDrinkG: rawEffective is num
          ? rawEffective.toDouble()
          : HealthConstants.standardDrinkGrams,
      createdAt: rawCreatedAt is String ? DateTime.tryParse(rawCreatedAt) : null,
    );
  }
}
