<?php

declare(strict_types=1);

namespace App\Http\Resources\V1;

use App\Models\DrinkLog;
use App\Models\User;
use App\Services\AlcoholCalculatorService;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * @mixin DrinkLog
 */
class DrinkLogResource extends JsonResource
{
    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        /** @var User|null $authUser */
        $authUser = $request->user();
        $unitGrams = $authUser?->effectiveStandardDrinkGrams()
            ?? (float) config('health.standard_drink_grams', 10.0);

        $calculator = app(AlcoholCalculatorService::class);
        $pureAlcoholGrams = (float) $this->pure_alcohol_g;

        return [
            'id' => $this->id,
            'drink_name' => $this->drink_name,
            'category' => $this->category,
            'volume_ml' => (int) $this->volume_ml,
            'quantity' => (int) ($this->quantity ?? 1),
            'unit_label' => (string) ($this->unit_label ?? 'serving'),
            'abv_percent' => (float) $this->abv_percent,
            'pure_alcohol_g' => $pureAlcoholGrams,
            'cost_amount' => $this->cost_amount !== null ? round((float) $this->cost_amount, 2) : null,
            'standard_drinks' => $calculator->calculateStandardDrinks($pureAlcoholGrams, $unitGrams),
            'consumed_at' => $this->consumed_at?->utc()->toIso8601String(),
            'note' => $this->note,
            'created_at' => $this->created_at?->utc()->toIso8601String(),
            'updated_at' => $this->updated_at?->utc()->toIso8601String(),
            'deleted_at' => $this->deleted_at?->utc()->toIso8601String(),
        ];
    }
}
