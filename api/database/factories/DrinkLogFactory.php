<?php

declare(strict_types=1);

namespace Database\Factories;

use App\Models\DrinkLog;
use App\Models\User;
use App\Services\AlcoholCalculatorService;
use Illuminate\Database\Eloquent\Factories\Factory;

/**
 * @extends Factory<DrinkLog>
 */
class DrinkLogFactory extends Factory
{
    /**
     * @return array<string, mixed>
     */
    public function definition(): array
    {
        $volumeMl = fake()->randomElement([150, 350, 500]);
        $abvPercent = fake()->randomElement([5.0, 7.0, 12.0]);
        $calculator = new AlcoholCalculatorService();

        return [
            'user_id' => User::factory(),
            'drink_name' => fake()->randomElement(['Craft Lager', 'Pinot Noir', 'Highball', 'Draft Beer']),
            'category' => fake()->randomElement(DrinkLog::CATEGORIES),
            'volume_ml' => $volumeMl,
            'abv_percent' => $abvPercent,
            'pure_alcohol_g' => $calculator->calculatePureAlcoholGrams($volumeMl, $abvPercent),
            'consumed_at' => now()->subHours(fake()->numberBetween(1, 72)),
            'note' => null,
        ];
    }
}
