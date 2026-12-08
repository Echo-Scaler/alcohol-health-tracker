abstract final class HeartRateContexts {
  static const List<String> all = [
    'resting',
    'waking',
    'post_drink',
    'other',
  ];

  static String label(String context) {
    switch (context) {
      case 'resting':
        return 'Resting';
      case 'waking':
        return 'Waking';
      case 'post_drink':
        return 'Post-Drink';
      default:
        return 'Other';
    }
  }
}

class HeartRateRecord {
  const HeartRateRecord({
    required this.id,
    required this.bpm,
    required this.context,
    required this.measuredAt,
    required this.syncStatus,
    required this.isDeleted,
    required this.createdAt,
    required this.updatedAt,
    this.note,
  });

  final String id;
  final int bpm;
  final String context;
  final DateTime measuredAt;
  final String? note;
  final String syncStatus;
  final bool isDeleted;
  final DateTime createdAt;
  final DateTime updatedAt;

  String get formattedLocalTime {
    final local = measuredAt.toLocal();
    return '${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}';
  }

  HeartRateRecord copyWith({
    int? bpm,
    String? context,
    DateTime? measuredAt,
    String? note,
    bool clearNote = false,
    String? syncStatus,
    bool? isDeleted,
    DateTime? updatedAt,
  }) {
    return HeartRateRecord(
      id: id,
      bpm: bpm ?? this.bpm,
      context: context ?? this.context,
      measuredAt: measuredAt ?? this.measuredAt,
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
      'bpm': bpm,
      'context': context,
      'measured_at': measuredAt.toUtc().toIso8601String(),
      'note': note,
      'sync_status': syncStatus,
      'is_deleted': isDeleted ? 1 : 0,
      'created_at': createdAt.toUtc().toIso8601String(),
      'updated_at': updatedAt.toUtc().toIso8601String(),
    };
  }

  factory HeartRateRecord.fromMap(Map<String, Object?> map) {
    return HeartRateRecord(
      id: map['id']! as String,
      bpm: (map['bpm']! as num).toInt(),
      context: (map['context'] as String?) ?? 'resting',
      measuredAt: DateTime.parse(map['measured_at']! as String).toUtc(),
      note: map['note'] as String?,
      syncStatus: (map['sync_status'] as String?) ?? 'pending',
      isDeleted: ((map['is_deleted'] as num?)?.toInt() ?? 0) == 1,
      createdAt: DateTime.parse(map['created_at']! as String).toUtc(),
      updatedAt: DateTime.parse(map['updated_at']! as String).toUtc(),
    );
  }
}
