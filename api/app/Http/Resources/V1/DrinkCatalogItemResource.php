<?php

declare(strict_types=1);

namespace App\Http\Resources\V1;

use App\Models\DrinkCatalogItem;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * @mixin DrinkCatalogItem
 */
class DrinkCatalogItemResource extends JsonResource
{
    /**
     * @param  array<string, bool>  $favoriteLookup
     */
    public function __construct(
        mixed $resource,
        private readonly array $favoriteLookup = [],
    ) {
        parent::__construct($resource);
    }

    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        $presets = is_array($this->serving_presets_json) && $this->serving_presets_json !== []
            ? $this->serving_presets_json
            : [[
                'label' => sprintf('%d ml %s', $this->default_volume_ml, ucfirst($this->default_unit_label)),
                'volume_ml' => $this->default_volume_ml,
                'unit_label' => $this->default_unit_label,
            ]];

        return [
            'id' => $this->id,
            'name' => $this->name,
            'brand' => $this->brand,
            'category' => $this->category,
            'default_volume_ml' => $this->default_volume_ml,
            'default_unit_label' => $this->default_unit_label,
            'abv_percent' => (float) $this->abv_percent,
            'barcode' => $this->barcode,
            'serving_presets' => $presets,
            'is_custom' => $this->user_id !== null,
            'is_favorite' => isset($this->favoriteLookup[$this->id]),
            'created_at' => $this->created_at?->toIso8601String(),
            'updated_at' => $this->updated_at?->toIso8601String(),
        ];
    }
}
