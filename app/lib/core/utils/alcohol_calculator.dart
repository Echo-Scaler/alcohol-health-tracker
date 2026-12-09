import 'package:alcohol_health_app/core/config/health_constants.dart';

/// Pure utility for calculating pure alcohol grams and standard drinks.
///
/// Note: Values calculated on the client are for instant offline UX preview
/// only. The Laravel API always recalculates authoritative values server-side.
abstract final class AlcoholCalculator {
  /// Formula: `volume_ml * quantity * abv_percent / 100 * 0.789`, rounded to 2 decimals.
  static double calculatePureAlcoholGrams({
    required int volumeMl,
    required double abvPercent,
    int quantity = 1,
  }) {
    if (volumeMl < 0) {
      throw ArgumentError.value(volumeMl, 'volumeMl', 'Must be non-negative.');
    }
    if (quantity < 1) {
      throw ArgumentError.value(quantity, 'quantity', 'Must be at least 1.');
    }
    if (abvPercent < 0 || abvPercent > 100) {
      throw ArgumentError.value(
        abvPercent,
        'abvPercent',
        'Must be between 0 and 100.',
      );
    }

    final raw = volumeMl *
        quantity *
        abvPercent /
        100.0 *
        HealthConstants.ethanolDensityGPerMl;
    return _roundToTwoDecimals(raw);
  }

  /// Converts pure alcohol grams into standard drinks using the configured
  /// standard drink gram constant (WHO default: 10.0g).
  static double calculateStandardDrinks({
    required double pureAlcoholGrams,
    double? standardDrinkGrams,
  }) {
    final divisor = standardDrinkGrams ?? HealthConstants.standardDrinkGrams;
    if (pureAlcoholGrams < 0) {
      throw ArgumentError.value(
        pureAlcoholGrams,
        'pureAlcoholGrams',
        'Must be non-negative.',
      );
    }
    if (divisor <= 0) {
      throw ArgumentError.value(
        divisor,
        'standardDrinkGrams',
        'Must be greater than zero.',
      );
    }

    return _roundToTwoDecimals(pureAlcoholGrams / divisor);
  }

  static double _roundToTwoDecimals(double value) {
    return (value * 100).roundToDouble() / 100;
  }
}
