<?php

declare(strict_types=1);

namespace App\Services;

use InvalidArgumentException;

/**
 * Authoritative server-side calculator for pure alcohol grams and standard drinks.
 *
 * Client-supplied pure alcohol values must never be trusted; always recalculate
 * on the server using this service.
 */
class AlcoholCalculatorService
{
    /**
     * Formula: volume_ml * quantity * abv_percent / 100 * 0.789, rounded to 2 decimal places.
     */
    public function calculatePureAlcoholGrams(int $volumeMl, float $abvPercent, int $quantity = 1): float
    {
        if ($volumeMl < 0) {
            throw new InvalidArgumentException('Volume in mL must be non-negative.');
        }

        if ($quantity < 1) {
            throw new InvalidArgumentException('Quantity must be at least 1.');
        }

        if ($abvPercent < 0.0 || $abvPercent > 100.0) {
            throw new InvalidArgumentException('ABV percent must be between 0 and 100.');
        }

        $density = (float) config('health.ethanol_density_g_per_ml', 0.789);
        $grams = $volumeMl * $quantity * ($abvPercent / 100.0) * $density;

        return round($grams, 2);
    }

    /**
     * Convert pure alcohol grams to standard drinks using the configured constant
     * (WHO default: 10.0g) or an explicit per-user override.
     */
    public function calculateStandardDrinks(float $pureAlcoholGrams, ?float $standardDrinkGrams = null): float
    {
        if ($pureAlcoholGrams < 0.0) {
            throw new InvalidArgumentException('Pure alcohol grams must be non-negative.');
        }

        $divisor = $standardDrinkGrams ?? (float) config('health.standard_drink_grams', 10.0);

        if ($divisor <= 0.0) {
            throw new InvalidArgumentException('Standard drink grams constant must be greater than zero.');
        }

        return round($pureAlcoholGrams / $divisor, 2);
    }
}
