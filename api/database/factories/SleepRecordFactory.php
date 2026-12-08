<?php

declare(strict_types=1);

namespace Database\Factories;

use App\Models\SleepRecord;
use App\Models\User;
use Illuminate\Database\Eloquent\Factories\Factory;

/**
 * @extends Factory<SleepRecord>
 */
class SleepRecordFactory extends Factory
{
    /**
     * @return array<string, mixed>
     */
    public function definition(): array
    {
        $durationMinutes = fake()->randomElement([360, 420, 440, 480]);
        $end = now()->utc()->subHours(fake()->numberBetween(1, 24));
        $start = $end->copy()->subMinutes($durationMinutes);

        return [
            'user_id' => User::factory(),
            'sleep_start_at' => $start,
            'sleep_end_at' => $end,
            'duration_minutes' => $durationMinutes,
            'quality_rating' => fake()->numberBetween(1, 5),
            'note' => null,
        ];
    }
}
