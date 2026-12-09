<?php

declare(strict_types=1);

namespace App\Http\Resources\V1;

use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * @mixin User
 */
class UserResource extends JsonResource
{
    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'name' => $this->name,
            'email' => $this->email,
            'age' => $this->age !== null ? (int) $this->age : null,
            'avatar_url' => $this->avatarUrl(),
            'timezone' => $this->timezone ?? 'UTC',
            'standard_drink_g' => $this->standard_drink_g !== null ? (float) $this->standard_drink_g : null,
            'effective_standard_drink_g' => $this->effectiveStandardDrinkGrams(),
            'created_at' => $this->created_at?->toIso8601String(),
        ];
    }
}
