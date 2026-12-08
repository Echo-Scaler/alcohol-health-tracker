class SleepPreset {
  const SleepPreset({
    required this.id,
    required this.label,
    required this.hours,
    required this.minutes,
  });

  final String id;
  final String label;
  final int hours;
  final int minutes;

  static const List<SleepPreset> defaults = [
    SleepPreset(id: '6h', label: '6h 00m', hours: 6, minutes: 0),
    SleepPreset(id: '7h', label: '7h 00m', hours: 7, minutes: 0),
    SleepPreset(id: '7h30m', label: '7h 30m', hours: 7, minutes: 30),
    SleepPreset(id: '8h', label: '8h 00m', hours: 8, minutes: 0),
  ];
}

class SleepRecord {
  const SleepRecord({
    required this.id,
    required this.sleepStartAt,
    required this.sleepEndAt,
    required this.durationMinutes,
    required this.syncStatus,
    required this.isDeleted,
    required this.createdAt,
    required this.updatedAt,
    this.qualityRating,
    this.note,
  });

  final String id;
  final DateTime sleepStartAt;
  final DateTime sleepEndAt;
  final int durationMinutes;
  final int? qualityRating;
  final String? note;
  final String syncStatus;
  final bool isDeleted;
  final DateTime createdAt;
  final DateTime updatedAt;

  String get formattedDuration {
    final hours = durationMinutes ~/ 60;
    final minutes = durationMinutes % 60;
    return '${hours}h ${minutes.toString().padLeft(2, '0')}m';
  }

  String get formattedLocalWindow {
    final start = sleepStartAt.toLocal();
    final end = sleepEndAt.toLocal();
    String fmt(DateTime t) =>
        '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
    return '${fmt(start)} – ${fmt(end)}';
  }

  SleepRecord copyWith({
    DateTime? sleepStartAt,
    DateTime? sleepEndAt,
    int? durationMinutes,
    int? qualityRating,
    bool clearQuality = false,
    String? note,
    bool clearNote = false,
    String? syncStatus,
    bool? isDeleted,
    DateTime? updatedAt,
  }) {
    return SleepRecord(
      id: id,
      sleepStartAt: sleepStartAt ?? this.sleepStartAt,
      sleepEndAt: sleepEndAt ?? this.sleepEndAt,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      qualityRating:
          clearQuality ? null : (qualityRating ?? this.qualityRating),
      note: clearNote ? null : (note ?? this.note),
      syncStatus: syncStatus ?? this.syncStatus,
      isDeleted: isDeleted ?? this.isDeleted,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'sleep_start_at': sleepStartAt.toUtc().toIso8601String(),
      'sleep_end_at': sleepEndAt.toUtc().toIso8601String(),
      'duration_minutes': durationMinutes,
      'quality_rating': qualityRating,
      'note': note,
      'sync_status': syncStatus,
      'is_deleted': isDeleted ? 1 : 0,
      'created_at': createdAt.toUtc().toIso8601String(),
      'updated_at': updatedAt.toUtc().toIso8601String(),
    };
  }

  factory SleepRecord.fromMap(Map<String, Object?> map) {
    return SleepRecord(
      id: map['id']! as String,
      sleepStartAt: DateTime.parse(map['sleep_start_at']! as String).toUtc(),
      sleepEndAt: DateTime.parse(map['sleep_end_at']! as String).toUtc(),
      durationMinutes: (map['duration_minutes']! as num).toInt(),
      qualityRating: (map['quality_rating'] as num?)?.toInt(),
      note: map['note'] as String?,
      syncStatus: (map['sync_status'] as String?) ?? 'pending',
      isDeleted: ((map['is_deleted'] as num?)?.toInt() ?? 0) == 1,
      createdAt: DateTime.parse(map['created_at']! as String).toUtc(),
      updatedAt: DateTime.parse(map['updated_at']! as String).toUtc(),
    );
  }
}
