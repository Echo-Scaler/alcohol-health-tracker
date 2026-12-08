<?php

declare(strict_types=1);

namespace App\Http\Resources\V1;

use App\Models\HeartRateRecord;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * @mixin HeartRateRecord
 */
class HeartRateRecordResource extends JsonResource
{
    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'bpm' => (int) $this->bpm,
            'context' => $this->context,
            'measured_at' => $this->measured_at?->utc()->toIso8601String(),
            'note' => $this->note,
            'created_at' => $this->created_at?->utc()->toIso8601String(),
            'updated_at' => $this->updated_at?->utc()->toIso8601String(),
            'deleted_at' => $this->deleted_at?->utc()->toIso8601String(),
        ];
    }
}
