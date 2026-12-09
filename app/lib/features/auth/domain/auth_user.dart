import 'package:alcohol_health_app/core/config/health_constants.dart';

/// Authenticated user profile returned by `/api/v1/auth/*`.
class AuthUser {
  const AuthUser({
    required this.id,
    required this.name,
    required this.email,
    required this.timezone,
    required this.effectiveStandardDrinkG,
    this.age,
    this.avatarUrl,
    this.standardDrinkG,
    this.createdAt,
  });

  final int id;
  final String name;
  final String email;
  final int? age;
  final String? avatarUrl;
  final String timezone;
  final double? standardDrinkG;
  final double effectiveStandardDrinkG;
  final DateTime? createdAt;

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    final rawAge = json['age'];
    final rawAvatarUrl = json['avatar_url'];
    final rawStandardDrink = json['standard_drink_g'];
    final rawEffective = json['effective_standard_drink_g'];
    final rawCreatedAt = json['created_at'];

    return AuthUser(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      email: json['email'] as String,
      age: rawAge is num ? rawAge.toInt() : null,
      avatarUrl: rawAvatarUrl is String && rawAvatarUrl.isNotEmpty
          ? rawAvatarUrl
          : null,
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
