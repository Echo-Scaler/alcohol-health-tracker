<?php

return [
    /*
    |--------------------------------------------------------------------------
    | Ethanol Density (g/mL)
    |--------------------------------------------------------------------------
    |
    | Pure ethanol density used for server-side pure alcohol gram calculation:
    | pure_alcohol_g = volume_ml * abv_percent / 100 * 0.789
    |
    */
    'ethanol_density_g_per_ml' => 0.789,

    /*
    |--------------------------------------------------------------------------
    | Standard Drink Grams (WHO Default = 10.0g)
    |--------------------------------------------------------------------------
    |
    | Configurable constant representing 1 standard drink in grams of pure
    | alcohol. Strictly for objective unit conversion; never used for medical
    | diagnoses or "safe/unsafe" verdicts.
    |
    */
    'standard_drink_grams' => (float) env('HEALTH_STANDARD_DRINK_GRAMS', 10.0),
];
