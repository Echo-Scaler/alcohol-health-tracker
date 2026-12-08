/// Domain constants for objective alcohol tracking calculations.
///
/// These constants are used strictly for unit conversions and never for
/// medical diagnoses or "safe/unsafe" verdicts.
abstract final class HealthConstants {
  /// Specific gravity / density of pure ethanol in g/mL.
  static const double ethanolDensityGPerMl = 0.789;

  /// WHO standard drink definition (10.0g of pure alcohol).
  /// Can be overridden at runtime via `--dart-define=STANDARD_DRINK_GRAMS=...`.
  static const double defaultStandardDrinkGrams = 10.0;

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
}
