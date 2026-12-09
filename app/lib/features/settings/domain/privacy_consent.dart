class PrivacyConsentState {
  const PrivacyConsentState({
    this.version,
    this.acceptedAtUtc,
    this.analyticsOptIn = false,
  });

  static const String currentPolicyVersion = 'v2.0';

  final String? version;
  final DateTime? acceptedAtUtc;
  final bool analyticsOptIn;

  bool get isAccepted => version != null && acceptedAtUtc != null;

  PrivacyConsentState copyWith({
    String? version,
    DateTime? acceptedAtUtc,
    bool? analyticsOptIn,
  }) {
    return PrivacyConsentState(
      version: version ?? this.version,
      acceptedAtUtc: acceptedAtUtc ?? this.acceptedAtUtc,
      analyticsOptIn: analyticsOptIn ?? this.analyticsOptIn,
    );
  }

  Map<String, Object?> toJson() {
    return {
      'version': version,
      'accepted_at': acceptedAtUtc?.toUtc().toIso8601String(),
      'analytics_opt_in': analyticsOptIn,
    };
  }

  factory PrivacyConsentState.fromJson(Map<String, Object?> json) {
    final acceptedRaw = json['accepted_at'] as String?;
    return PrivacyConsentState(
      version: json['version'] as String?,
      acceptedAtUtc:
          acceptedRaw != null ? DateTime.tryParse(acceptedRaw)?.toUtc() : null,
      analyticsOptIn: (json['analytics_opt_in'] as bool?) ?? false,
    );
  }
}
