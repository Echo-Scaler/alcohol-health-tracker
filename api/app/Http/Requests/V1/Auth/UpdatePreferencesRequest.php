<?php

declare(strict_types=1);

namespace App\Http\Requests\V1\Auth;

use Illuminate\Foundation\Http\FormRequest;

class UpdatePreferencesRequest extends FormRequest
{
    public function authorize(): bool
    {
        return $this->user() !== null;
    }

    protected function prepareForValidation(): void
    {
        if ($this->has('name') && is_string($this->input('name'))) {
            $this->merge([
                'name' => trim($this->input('name')),
            ]);
        }

        if ($this->has('timezone') && is_string($this->input('timezone'))) {
            $this->merge([
                'timezone' => trim($this->input('timezone')),
            ]);
        }
    }

    /**
     * @return array<string, array<int, string>>
     */
    public function rules(): array
    {
        return [
            'name' => ['sometimes', 'required', 'string', 'min:1', 'max:100'],
            'age' => ['sometimes', 'nullable', 'integer', 'min:18', 'max:120'],
            'timezone' => ['sometimes', 'required', 'string', 'timezone:all'],
            'locale' => ['sometimes', 'required', 'string', 'in:en,my,ja'],
            'standard_drink_g' => ['sometimes', 'nullable', 'numeric', 'min:5', 'max:25'],
        ];
    }
}
