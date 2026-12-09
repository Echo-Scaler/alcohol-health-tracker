<?php

declare(strict_types=1);

namespace App\Http\Resources\V1;

use App\Models\UserGoal;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * @mixin UserGoal
 */
class UserGoalResource extends JsonResource
{
    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        return [
            'daily_max_standard_drinks' => $this->daily_max_standard_drinks !== null
                ? round((float) $this->daily_max_standard_drinks, 2)
                : null,
            'weekly_max_standard_drinks' => $this->weekly_max_standard_drinks !== null
                ? round((float) $this->weekly_max_standard_drinks, 2)
                : null,
            'weekly_alcohol_free_days_target' => (int) $this->weekly_alcohol_free_days_target,
            'is_paused' => (bool) $this->is_paused,
            'paused_at' => $this->paused_at?->toIso8601String(),
            'updated_at' => $this->updated_at?->toIso8601String(),
        ];
    }
}
