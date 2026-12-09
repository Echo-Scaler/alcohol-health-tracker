/// Daily emotional & energy check-in recorded by the user.
///
/// Captures subjective mood, stress, energy, anxiety (1–5) plus optional
/// alcohol-free day reflection note. Strictly personal self-reflection.
class DailyCheckIn {
  const DailyCheckIn({
    required this.id,
    required this.checkInDate,
    required this.mood,
    required this.stressLevel,
    required this.energyLevel,
    required this.anxietyLevel,
    required this.isAlcoholFreeDay,
    this.note,
    required this.syncStatus,
    required this.isDeleted,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;

  /// Calendar date string in `YYYY-MM-DD` local format.
  final String checkInDate;

  /// 1 (Very Low) .. 5 (Great)
  final int mood;

  /// 1 (Calm) .. 5 (Very High)
  final int stressLevel;

  /// 1 (Drained) .. 5 (Energized)
  final int energyLevel;

  /// 1 (At Ease) .. 5 (Very Anxious)
  final int anxietyLevel;

  final bool isAlcoholFreeDay;
  final String? note;
  final String syncStatus;
  final bool isDeleted;
  final DateTime createdAt;
  final DateTime updatedAt;

  static String moodLabel(int value) {
    return switch (value) {
      1 => 'Low',
      2 => 'Heavy',
      3 => 'Steady',
      4 => 'Good',
      5 => 'Great',
      _ => 'Steady',
    };
  }

  static String stressLabel(int value) {
    return switch (value) {
      1 => 'Calm',
      2 => 'Light',
      3 => 'Moderate',
      4 => 'High',
      5 => 'Intense',
      _ => 'Moderate',
    };
  }

  static String energyLabel(int value) {
    return switch (value) {
      1 => 'Drained',
      2 => 'Low',
      3 => 'Balanced',
      4 => 'Strong',
      5 => 'Vibrant',
      _ => 'Balanced',
    };
  }

  static String anxietyLabel(int value) {
    return switch (value) {
      1 => 'At ease',
      2 => 'Mild',
      3 => 'Noticeable',
      4 => 'Elevated',
      5 => 'High',
      _ => 'Mild',
    };
  }

  DailyCheckIn copyWith({
    String? id,
    String? checkInDate,
    int? mood,
    int? stressLevel,
    int? energyLevel,
    int? anxietyLevel,
    bool? isAlcoholFreeDay,
    String? note,
    bool clearNote = false,
    String? syncStatus,
    bool? isDeleted,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return DailyCheckIn(
      id: id ?? this.id,
      checkInDate: checkInDate ?? this.checkInDate,
      mood: mood ?? this.mood,
      stressLevel: stressLevel ?? this.stressLevel,
      energyLevel: energyLevel ?? this.energyLevel,
      anxietyLevel: anxietyLevel ?? this.anxietyLevel,
      isAlcoholFreeDay: isAlcoholFreeDay ?? this.isAlcoholFreeDay,
      note: clearNote ? null : (note ?? this.note),
      syncStatus: syncStatus ?? this.syncStatus,
      isDeleted: isDeleted ?? this.isDeleted,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'check_in_date': checkInDate,
      'mood': mood,
      'stress_level': stressLevel,
      'energy_level': energyLevel,
      'anxiety_level': anxietyLevel,
      'is_alcohol_free_day': isAlcoholFreeDay ? 1 : 0,
      'note': note,
      'sync_status': syncStatus,
      'is_deleted': isDeleted ? 1 : 0,
      'created_at': createdAt.toUtc().toIso8601String(),
      'updated_at': updatedAt.toUtc().toIso8601String(),
    };
  }

  factory DailyCheckIn.fromMap(Map<String, Object?> map) {
    return DailyCheckIn(
      id: map['id'] as String,
      checkInDate: map['check_in_date'] as String,
      mood: (map['mood'] as num).toInt(),
      stressLevel: (map['stress_level'] as num).toInt(),
      energyLevel: (map['energy_level'] as num).toInt(),
      anxietyLevel: (map['anxiety_level'] as num).toInt(),
      isAlcoholFreeDay: (map['is_alcohol_free_day'] as num?)?.toInt() == 1,
      note: map['note'] as String?,
      syncStatus: (map['sync_status'] as String?) ?? 'synced',
      isDeleted: (map['is_deleted'] as num?)?.toInt() == 1,
      createdAt: DateTime.parse(map['created_at'] as String).toUtc(),
      updatedAt: DateTime.parse(map['updated_at'] as String).toUtc(),
    );
  }
}
