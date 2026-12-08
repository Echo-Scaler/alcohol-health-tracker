import 'package:alcohol_health_app/core/config/health_constants.dart';
import 'package:alcohol_health_app/core/utils/alcohol_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AlcoholCalculator', () {
    test('calculates pure alcohol grams for a 350ml 5% beer', () {
      final grams = AlcoholCalculator.calculatePureAlcoholGrams(
        volumeMl: 350,
        abvPercent: 5.0,
      );

      // 350 * 5 / 100 * 0.789 = 13.8075 -> 13.81
      expect(grams, 13.81);
    });

    test('calculates pure alcohol grams for a 150ml 12% wine', () {
      final grams = AlcoholCalculator.calculatePureAlcoholGrams(
        volumeMl: 150,
        abvPercent: 12.0,
      );

      // 150 * 12 / 100 * 0.789 = 14.202 -> 14.20
      expect(grams, 14.20);
    });

    test('returns 0.0 for non-alcoholic drink (0% ABV)', () {
      final grams = AlcoholCalculator.calculatePureAlcoholGrams(
        volumeMl: 500,
        abvPercent: 0.0,
      );

      expect(grams, 0.0);
    });

    test('calculates WHO standard drinks (10g default)', () {
      expect(HealthConstants.defaultStandardDrinkGrams, 10.0);

      final drinks = AlcoholCalculator.calculateStandardDrinks(
        pureAlcoholGrams: 13.81,
      );

      expect(drinks, 1.38);
    });

    test('supports configurable standard drink constant override', () {
      final drinks = AlcoholCalculator.calculateStandardDrinks(
        pureAlcoholGrams: 14.0,
        standardDrinkGrams: 14.0,
      );

      expect(drinks, 1.0);
    });

    test('throws ArgumentError on negative volume or invalid ABV', () {
      expect(
        () => AlcoholCalculator.calculatePureAlcoholGrams(
          volumeMl: -10,
          abvPercent: 5.0,
        ),
        throwsArgumentError,
      );
      expect(
        () => AlcoholCalculator.calculatePureAlcoholGrams(
          volumeMl: 350,
          abvPercent: 105.0,
        ),
        throwsArgumentError,
      );
    });
  });
}
