abstract final class DrinkCategories {
  static const List<String> all = [
    'beer',
    'wine',
    'spirits',
    'cocktail',
    'sake',
    'other',
  ];

  static String label(String category) {
    switch (category) {
      case 'beer':
        return 'Beer';
      case 'wine':
        return 'Wine';
      case 'spirits':
        return 'Spirits';
      case 'cocktail':
        return 'Cocktail';
      case 'sake':
        return 'Sake';
      default:
        return 'Other';
    }
  }
}

class DrinkPreset {
  const DrinkPreset({
    required this.id,
    required this.label,
    required this.drinkName,
    required this.category,
    required this.volumeMl,
    required this.abvPercent,
  });

  final String id;
  final String label;
  final String drinkName;
  final String category;
  final int volumeMl;
  final double abvPercent;

  static const List<DrinkPreset> defaults = [
    DrinkPreset(
      id: 'beer_350',
      label: 'Beer 350ml · 5%',
      drinkName: 'Beer (350ml)',
      category: 'beer',
      volumeMl: 350,
      abvPercent: 5.0,
    ),
    DrinkPreset(
      id: 'beer_500',
      label: 'Draft 500ml · 5%',
      drinkName: 'Draft Beer (500ml)',
      category: 'beer',
      volumeMl: 500,
      abvPercent: 5.0,
    ),
    DrinkPreset(
      id: 'wine_150',
      label: 'Wine 150ml · 12%',
      drinkName: 'Wine Glass (150ml)',
      category: 'wine',
      volumeMl: 150,
      abvPercent: 12.0,
    ),
    DrinkPreset(
      id: 'highball_350',
      label: 'Highball 350ml · 7%',
      drinkName: 'Highball (350ml)',
      category: 'cocktail',
      volumeMl: 350,
      abvPercent: 7.0,
    ),
    DrinkPreset(
      id: 'sake_180',
      label: 'Sake 180ml · 15%',
      drinkName: 'Sake (180ml)',
      category: 'sake',
      volumeMl: 180,
      abvPercent: 15.0,
    ),
  ];
}

class DrinkLog {
  const DrinkLog({
    required this.id,
    required this.drinkName,
    required this.category,
    required this.volumeMl,
    required this.abvPercent,
    required this.pureAlcoholGrams,
    required this.consumedAt,
    required this.syncStatus,
    required this.isDeleted,
    required this.createdAt,
    required this.updatedAt,
    this.note,
  });

  final String id;
  final String drinkName;
  final String category;
  final int volumeMl;
  final double abvPercent;
  final double pureAlcoholGrams;
  final DateTime consumedAt;
  final String? note;
  final String syncStatus;
  final bool isDeleted;
  final DateTime createdAt;
  final DateTime updatedAt;

  DrinkLog copyWith({
    String? drinkName,
    String? category,
    int? volumeMl,
    double? abvPercent,
    double? pureAlcoholGrams,
    DateTime? consumedAt,
    String? note,
    bool clearNote = false,
    String? syncStatus,
    bool? isDeleted,
    DateTime? updatedAt,
  }) {
    return DrinkLog(
      id: id,
      drinkName: drinkName ?? this.drinkName,
      category: category ?? this.category,
      volumeMl: volumeMl ?? this.volumeMl,
      abvPercent: abvPercent ?? this.abvPercent,
      pureAlcoholGrams: pureAlcoholGrams ?? this.pureAlcoholGrams,
      consumedAt: consumedAt ?? this.consumedAt,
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
      'drink_name': drinkName,
      'category': category,
      'volume_ml': volumeMl,
      'abv_percent': abvPercent,
      'pure_alcohol_g': pureAlcoholGrams,
      'consumed_at': consumedAt.toUtc().toIso8601String(),
      'note': note,
      'sync_status': syncStatus,
      'is_deleted': isDeleted ? 1 : 0,
      'created_at': createdAt.toUtc().toIso8601String(),
      'updated_at': updatedAt.toUtc().toIso8601String(),
    };
  }

  factory DrinkLog.fromMap(Map<String, Object?> map) {
    return DrinkLog(
      id: map['id']! as String,
      drinkName: map['drink_name']! as String,
      category: (map['category'] as String?) ?? 'other',
      volumeMl: (map['volume_ml']! as num).toInt(),
      abvPercent: (map['abv_percent']! as num).toDouble(),
      pureAlcoholGrams: (map['pure_alcohol_g']! as num).toDouble(),
      consumedAt: DateTime.parse(map['consumed_at']! as String).toUtc(),
      note: map['note'] as String?,
      syncStatus: (map['sync_status'] as String?) ?? 'pending',
      isDeleted: ((map['is_deleted'] as num?)?.toInt() ?? 0) == 1,
      createdAt: DateTime.parse(map['created_at']! as String).toUtc(),
      updatedAt: DateTime.parse(map['updated_at']! as String).toUtc(),
    );
  }
}
