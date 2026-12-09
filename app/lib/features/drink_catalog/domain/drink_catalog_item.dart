import 'dart:convert';

class DrinkServingOption {
  const DrinkServingOption({
    required this.label,
    required this.volumeMl,
    required this.unitLabel,
  });

  final String label;
  final int volumeMl;
  final String unitLabel;

  Map<String, Object?> toJson() {
    return {
      'label': label,
      'volume_ml': volumeMl,
      'unit_label': unitLabel,
    };
  }

  factory DrinkServingOption.fromJson(Map<String, Object?> json) {
    return DrinkServingOption(
      label: (json['label'] as String?) ?? '${json['volume_ml']} ml',
      volumeMl: (json['volume_ml']! as num).toInt(),
      unitLabel: (json['unit_label'] as String?) ?? 'serving',
    );
  }
}

class DrinkCatalogItem {
  const DrinkCatalogItem({
    required this.id,
    required this.name,
    required this.category,
    required this.defaultVolumeMl,
    required this.defaultUnitLabel,
    required this.abvPercent,
    this.brand,
    this.barcode,
    this.servingPresets = const [],
    this.isCustom = false,
    this.isFavorite = false,
  });

  final String id;
  final String name;
  final String? brand;
  final String category;
  final int defaultVolumeMl;
  final String defaultUnitLabel;
  final double abvPercent;
  final String? barcode;
  final List<DrinkServingOption> servingPresets;
  final bool isCustom;
  final bool isFavorite;

  List<DrinkServingOption> get effectiveServingOptions {
    if (servingPresets.isNotEmpty) {
      return servingPresets;
    }
    return [
      DrinkServingOption(
        label: '$defaultVolumeMl ml',
        volumeMl: defaultVolumeMl,
        unitLabel: defaultUnitLabel,
      ),
    ];
  }

  DrinkCatalogItem copyWith({
    String? name,
    String? brand,
    String? category,
    int? defaultVolumeMl,
    String? defaultUnitLabel,
    double? abvPercent,
    String? barcode,
    List<DrinkServingOption>? servingPresets,
    bool? isCustom,
    bool? isFavorite,
  }) {
    return DrinkCatalogItem(
      id: id,
      name: name ?? this.name,
      brand: brand ?? this.brand,
      category: category ?? this.category,
      defaultVolumeMl: defaultVolumeMl ?? this.defaultVolumeMl,
      defaultUnitLabel: defaultUnitLabel ?? this.defaultUnitLabel,
      abvPercent: abvPercent ?? this.abvPercent,
      barcode: barcode ?? this.barcode,
      servingPresets: servingPresets ?? this.servingPresets,
      isCustom: isCustom ?? this.isCustom,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }

  Map<String, Object?> toDbMap({required DateTime now}) {
    final iso = now.toUtc().toIso8601String();
    return {
      'id': id,
      'name': name,
      'brand': brand,
      'category': category,
      'default_volume_ml': defaultVolumeMl,
      'default_unit_label': defaultUnitLabel,
      'abv_percent': abvPercent,
      'barcode': barcode,
      'serving_presets_json': jsonEncode(
        effectiveServingOptions.map((e) => e.toJson()).toList(),
      ),
      'is_custom': isCustom ? 1 : 0,
      'created_at': iso,
      'updated_at': iso,
    };
  }

  factory DrinkCatalogItem.fromDbMap(
    Map<String, Object?> map, {
    required bool isFavorite,
  }) {
    final presetsRaw = map['serving_presets_json'] as String?;
    final presets = <DrinkServingOption>[];
    if (presetsRaw != null && presetsRaw.isNotEmpty) {
      final decoded = jsonDecode(presetsRaw);
      if (decoded is List) {
        for (final entry in decoded) {
          if (entry is Map) {
            presets.add(
              DrinkServingOption.fromJson(
                entry.map((k, v) => MapEntry(k.toString(), v)),
              ),
            );
          }
        }
      }
    }

    return DrinkCatalogItem(
      id: map['id']! as String,
      name: map['name']! as String,
      brand: map['brand'] as String?,
      category: (map['category'] as String?) ?? 'other',
      defaultVolumeMl: (map['default_volume_ml']! as num).toInt(),
      defaultUnitLabel: (map['default_unit_label'] as String?) ?? 'serving',
      abvPercent: (map['abv_percent']! as num).toDouble(),
      barcode: map['barcode'] as String?,
      servingPresets: presets,
      isCustom: ((map['is_custom'] as num?)?.toInt() ?? 1) == 1,
      isFavorite: isFavorite,
    );
  }

  factory DrinkCatalogItem.fromApiJson(Map<String, Object?> json) {
    final presetsRaw = json['serving_presets'];
    final presets = <DrinkServingOption>[];
    if (presetsRaw is List) {
      for (final entry in presetsRaw) {
        if (entry is Map) {
          presets.add(
            DrinkServingOption.fromJson(
              entry.map((k, v) => MapEntry(k.toString(), v)),
            ),
          );
        }
      }
    }

    return DrinkCatalogItem(
      id: json['id']! as String,
      name: json['name']! as String,
      brand: json['brand'] as String?,
      category: (json['category'] as String?) ?? 'other',
      defaultVolumeMl: (json['default_volume_ml']! as num).toInt(),
      defaultUnitLabel: (json['default_unit_label'] as String?) ?? 'serving',
      abvPercent: (json['abv_percent']! as num).toDouble(),
      barcode: json['barcode'] as String?,
      servingPresets: presets,
      isCustom: (json['is_custom'] as bool?) ?? false,
      isFavorite: (json['is_favorite'] as bool?) ?? false,
    );
  }
}

class DrinkSelectionResult {
  const DrinkSelectionResult({
    required this.drinkName,
    required this.category,
    required this.volumeMl,
    required this.unitLabel,
    required this.abvPercent,
    this.brand,
    this.barcode,
  });

  final String drinkName;
  final String? brand;
  final String category;
  final int volumeMl;
  final String unitLabel;
  final double abvPercent;
  final String? barcode;
}
