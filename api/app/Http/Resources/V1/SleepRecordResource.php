<?php

declare(strict_types=1);

namespace App\Http\Resources\V1;

use App\Models\SleepRecord;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * @mixin SleepRecord
 */
class SleepRecordResource extends JsonResource
{
    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'sleep_start_at' => $this->sleep_start_at?->utc()->toIso8601String(),
            'sleep_end_at' => $this->sleep_end_at?->utc()->toIso8601String(),
            'duration_minutes' => (int) $this->duration_minutes,
            'quality_rating' => $this->quality_rating !== null ? (int) $this->quality_rating : null,
            'note' => $this->note,
            'created_at' => $this->created_at?->utc()->toIso8601String(),
            'updated_at' => $this->updated_at?->utc()->toIso8601String(),
            'deleted_at' => $this->deleted_at?->utc()->toIso8601String(),
        ];
    }
}
