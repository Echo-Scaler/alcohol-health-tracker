abstract final class DrinkCategories {
  static const List<String> all = [
    'beer',
    'wine',
    'whisky',
    'sake',
    'shochu',
    'cocktail',
    'spirits',
    'other',
  ];

  static String label(String category) {
    switch (category) {
      case 'beer':
        return 'Beer';
      case 'wine':
        return 'Wine';
      case 'whisky':
        return 'Whisky';
      case 'sake':
        return 'Sake';
      case 'shochu':
        return 'Shochu';
      case 'cocktail':
        return 'Cocktail';
      case 'spirits':
        return 'Spirits';
      default:
        return 'Other';
    }
  }
}

abstract final class DrinkUnitLabels {
  static const List<String> all = [
    'bottle',
    'can',
    'glass',
    'cup',
    'shot',
    'serving',
  ];

  static String label(String unit, {int quantity = 1}) {
    switch (unit) {
      case 'bottle':
        return quantity == 1 ? 'bottle' : 'bottles';
      case 'can':
        return quantity == 1 ? 'can' : 'cans';
      case 'glass':
        return quantity == 1 ? 'glass' : 'glasses';
      case 'cup':
        return quantity == 1 ? 'cup' : 'cups';
      case 'shot':
        return quantity == 1 ? 'shot' : 'shots';
      default:
        return quantity == 1 ? 'serving' : 'servings';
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
    this.unitLabel = 'serving',
  });

  final String id;
  final String label;
  final String drinkName;
  final String category;
  final int volumeMl;
  final double abvPercent;
  final String unitLabel;

  static const List<DrinkPreset> defaults = [
    DrinkPreset(
      id: 'beer_350',
      label: 'Beer 350ml · 5%',
      drinkName: 'Beer (350ml)',
      category: 'beer',
      volumeMl: 350,
      abvPercent: 5.0,
      unitLabel: 'can',
    ),
    DrinkPreset(
      id: 'beer_500',
      label: 'Draft 500ml · 5%',
      drinkName: 'Draft Beer (500ml)',
      category: 'beer',
      volumeMl: 500,
      abvPercent: 5.0,
      unitLabel: 'bottle',
    ),
    DrinkPreset(
      id: 'wine_150',
      label: 'Wine 150ml · 12%',
      drinkName: 'Wine Glass (150ml)',
      category: 'wine',
      volumeMl: 150,
      abvPercent: 12.0,
      unitLabel: 'glass',
    ),
    DrinkPreset(
      id: 'highball_350',
      label: 'Highball 350ml · 7%',
      drinkName: 'Highball (350ml)',
      category: 'cocktail',
      volumeMl: 350,
      abvPercent: 7.0,
      unitLabel: 'glass',
    ),
    DrinkPreset(
      id: 'sake_180',
      label: 'Sake 180ml · 15%',
      drinkName: 'Sake (180ml)',
      category: 'sake',
      volumeMl: 180,
      abvPercent: 15.0,
      unitLabel: 'cup',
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
    this.quantity = 1,
    this.unitLabel = 'serving',
    this.costAmount,
    this.note,
  });

  final String id;
  final String drinkName;
  final String category;
  final int volumeMl;
  final int quantity;
  final String unitLabel;
  final double abvPercent;
  final double pureAlcoholGrams;
  final double? costAmount;
  final DateTime consumedAt;
  final String? note;
  final String syncStatus;
  final bool isDeleted;
  final DateTime createdAt;
  final DateTime updatedAt;

  String get formattedServing =>
      '$quantity ${DrinkUnitLabels.label(unitLabel, quantity: quantity)} × $volumeMl ml';

  DrinkLog copyWith({
    String? drinkName,
    String? category,
    int? volumeMl,
    int? quantity,
    String? unitLabel,
    double? abvPercent,
    double? pureAlcoholGrams,
    double? costAmount,
    bool clearCostAmount = false,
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
      quantity: quantity ?? this.quantity,
      unitLabel: unitLabel ?? this.unitLabel,
      abvPercent: abvPercent ?? this.abvPercent,
      pureAlcoholGrams: pureAlcoholGrams ?? this.pureAlcoholGrams,
      costAmount: clearCostAmount ? null : (costAmount ?? this.costAmount),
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
      'quantity': quantity,
      'unit_label': unitLabel,
      'abv_percent': abvPercent,
      'pure_alcohol_g': pureAlcoholGrams,
      'cost_amount': costAmount,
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
      quantity: (map['quantity'] as num?)?.toInt() ?? 1,
      unitLabel: (map['unit_label'] as String?) ?? 'serving',
      abvPercent: (map['abv_percent']! as num).toDouble(),
      pureAlcoholGrams: (map['pure_alcohol_g']! as num).toDouble(),
      costAmount: (map['cost_amount'] as num?)?.toDouble(),
      consumedAt: DateTime.parse(map['consumed_at']! as String).toUtc(),
      note: map['note'] as String?,
      syncStatus: (map['sync_status'] as String?) ?? 'pending',
      isDeleted: ((map['is_deleted'] as num?)?.toInt() ?? 0) == 1,
      createdAt: DateTime.parse(map['created_at']! as String).toUtc(),
      updatedAt: DateTime.parse(map['updated_at']! as String).toUtc(),
    );
  }
}
