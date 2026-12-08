<?php

declare(strict_types=1);

namespace App\Http\Requests\V1\DrinkLog;

use App\Models\DrinkLog;
use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class StoreDrinkLogRequest extends FormRequest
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
    }

    /**
     * @return array<string, mixed>
     */
    public function rules(): array
    {
        return [
            'id' => ['sometimes', 'uuid', 'unique:drink_logs,id'],
            'drink_name' => ['required', 'string', 'max:100'],
            'category' => ['sometimes', 'string', Rule::in(DrinkLog::CATEGORIES)],
            'volume_ml' => ['required', 'integer', 'min:1', 'max:5000'],
            'abv_percent' => ['required', 'numeric', 'min:0', 'max:100'],
            'consumed_at' => ['required', 'date'],
            'note' => ['sometimes', 'nullable', 'string', 'max:500'],
        ];
    }
}
