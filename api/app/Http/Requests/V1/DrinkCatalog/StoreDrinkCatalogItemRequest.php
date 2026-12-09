<?php

declare(strict_types=1);

namespace App\Http\Requests\V1\DrinkCatalog;

use App\Models\DrinkLog;
use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class StoreDrinkCatalogItemRequest extends FormRequest
{
    public function authorize(): bool
    {
        return $this->user() !== null;
    }

    protected function prepareForValidation(): void
    {
        $updates = [];

        if (is_string($this->input('name'))) {
            $updates['name'] = trim($this->input('name'));
        }

        if (is_string($this->input('brand'))) {
            $trimmedBrand = trim($this->input('brand'));
            $updates['brand'] = $trimmedBrand === '' ? null : $trimmedBrand;
        }

        if (is_string($this->input('category'))) {
            $updates['category'] = strtolower(trim($this->input('category')));
        }

        if (is_string($this->input('default_unit_label'))) {
            $updates['default_unit_label'] = strtolower(trim($this->input('default_unit_label')));
        }

        if (is_string($this->input('barcode'))) {
            $trimmedBarcode = trim($this->input('barcode'));
            $updates['barcode'] = $trimmedBarcode === '' ? null : $trimmedBarcode;
        }

        if ($updates !== []) {
            $this->merge($updates);
        }
    }

    /**
     * @return array<string, mixed>
     */
    public function rules(): array
    {
        return [
            'id' => ['sometimes', 'uuid', 'unique:drink_catalog_items,id'],
            'name' => ['required', 'string', 'max:120'],
            'brand' => ['sometimes', 'nullable', 'string', 'max:100'],
            'category' => ['required', 'string', Rule::in(DrinkLog::CATEGORIES)],
            'default_volume_ml' => ['required', 'integer', 'min:1', 'max:5000'],
            'default_unit_label' => ['sometimes', 'string', Rule::in(DrinkLog::UNIT_LABELS)],
            'abv_percent' => ['required', 'numeric', 'min:0', 'max:100'],
            'barcode' => ['sometimes', 'nullable', 'string', 'max:64'],
            'serving_presets' => ['sometimes', 'nullable', 'array', 'max:8'],
            'serving_presets.*.label' => ['required_with:serving_presets', 'string', 'max:40'],
            'serving_presets.*.volume_ml' => ['required_with:serving_presets', 'integer', 'min:1', 'max:5000'],
            'serving_presets.*.unit_label' => ['required_with:serving_presets', 'string', Rule::in(DrinkLog::UNIT_LABELS)],
        ];
    }
}
