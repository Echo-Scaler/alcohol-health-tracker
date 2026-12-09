<?php

declare(strict_types=1);

namespace App\Http\Requests\V1\DrinkLog;

use App\Models\DrinkLog;
use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class UpdateDrinkLogRequest extends FormRequest
{
    public function authorize(): bool
    {
        return $this->user() !== null;
    }

    protected function prepareForValidation(): void
    {
        if (is_string($this->input('drink_name'))) {
            $this->merge([
                'drink_name' => trim($this->input('drink_name')),
            ]);
        }

        if (is_string($this->input('category'))) {
            $this->merge([
                'category' => strtolower(trim($this->input('category'))),
            ]);
        }

        if (is_string($this->input('unit_label'))) {
            $this->merge([
                'unit_label' => strtolower(trim($this->input('unit_label'))),
            ]);
        }
    }

    /**
     * @return array<string, mixed>
     */
    public function rules(): array
    {
        return [
            'drink_name' => ['sometimes', 'required', 'string', 'max:100'],
            'category' => ['sometimes', 'string', Rule::in(DrinkLog::CATEGORIES)],
            'volume_ml' => ['sometimes', 'required', 'integer', 'min:1', 'max:5000'],
            'quantity' => ['sometimes', 'required', 'integer', 'min:1', 'max:50'],
            'unit_label' => ['sometimes', 'required', 'string', Rule::in(DrinkLog::UNIT_LABELS)],
            'abv_percent' => ['sometimes', 'required', 'numeric', 'min:0', 'max:100'],
            'cost_amount' => ['sometimes', 'nullable', 'numeric', 'min:0', 'max:10000000'],
            'consumed_at' => ['sometimes', 'required', 'date'],
            'note' => ['sometimes', 'nullable', 'string', 'max:500'],
        ];
    }
}
