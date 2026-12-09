/// Domain constants for objective alcohol tracking calculations.
///
/// These constants are used strictly for unit conversions and never for
/// medical diagnoses or "safe/unsafe" verdicts.
abstract final class HealthConstants {
  /// Specific gravity / density of pure ethanol in g/mL.
  static const double ethanolDensityGPerMl = 0.789;

  /// WHO standard drink definition (10.0g of pure alcohol).
  static const double whoStandardDrinkGrams = 10.0;

  /// Japan MHLW (厚生労働省) standard unit "1単位" (20.0g of pure alcohol).
  static const double japanStandardUnitGrams = 20.0;

  /// Default standard drink definition (WHO 10.0g).
  /// Can be overridden at runtime via `--dart-define=STANDARD_DRINK_GRAMS=...`.
  static const double defaultStandardDrinkGrams = whoStandardDrinkGrams;

  static const String _standardDrinkEnv = String.fromEnvironment(
    'STANDARD_DRINK_GRAMS',
    defaultValue: '10.0',
  );

  static double get standardDrinkGrams {
    final parsed = double.tryParse(_standardDrinkEnv);
    if (parsed == null || parsed <= 0) {
      return defaultStandardDrinkGrams;
    }
    return parsed;
  }

  static bool isWhoUnit(double unitGrams) =>
      (unitGrams - whoStandardDrinkGrams).abs() < 0.01;

  static bool isJapanUnit(double unitGrams) =>
      (unitGrams - japanStandardUnitGrams).abs() < 0.01;

  /// Human-readable plural unit label for a given standard drink gram constant.
  static String standardDrinkUnitLabel(double unitGrams) {
    if (isWhoUnit(unitGrams)) {
      return 'WHO drinks';
    }
    if (isJapanUnit(unitGrams)) {
      return 'JP units';
    }
    return 'std drinks';
  }

  /// Concise singular unit descriptor (e.g., `WHO (1 drink = 10.0 g)`).
  static String activeUnitDescription(double unitGrams) {
    if (isWhoUnit(unitGrams)) {
      return 'WHO (1 drink = 10.0 g)';
    }
    if (isJapanUnit(unitGrams)) {
      return 'Japan MHLW (1 unit = 20.0 g)';
    }
    return '1 std drink = ${unitGrams.toStringAsFixed(1)} g';
  }
}
