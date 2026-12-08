<?php

declare(strict_types=1);

namespace Database\Factories;

use App\Models\HeartRateRecord;
use App\Models\User;
use Illuminate\Database\Eloquent\Factories\Factory;

/**
 * @extends Factory<HeartRateRecord>
 */
class HeartRateRecordFactory extends Factory
{
    /**
     * @return array<string, mixed>
     */
    public function definition(): array
    {
        return [
            'user_id' => User::factory(),
            'bpm' => fake()->numberBetween(55, 85),
            'context' => fake()->randomElement(HeartRateRecord::CONTEXTS),
            'measured_at' => now()->utc()->subHours(fake()->numberBetween(1, 48)),
            'note' => null,
        ];
    }
}
