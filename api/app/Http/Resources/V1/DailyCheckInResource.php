<?php

declare(strict_types=1);

namespace App\Http\Resources\V1;

use App\Models\DailyCheckIn;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * @mixin DailyCheckIn
 */
class DailyCheckInResource extends JsonResource
{
    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'check_in_date' => $this->check_in_date->format('Y-m-d'),
            'mood' => (int) $this->mood,
            'stress_level' => (int) $this->stress_level,
            'energy_level' => (int) $this->energy_level,
            'anxiety_level' => (int) $this->anxiety_level,
            'is_alcohol_free_day' => (bool) $this->is_alcohol_free_day,
            'note' => $this->note,
            'created_at' => $this->created_at?->toIso8601String(),
            'updated_at' => $this->updated_at?->toIso8601String(),
            'deleted_at' => $this->deleted_at?->toIso8601String(),
        ];
    }
}
