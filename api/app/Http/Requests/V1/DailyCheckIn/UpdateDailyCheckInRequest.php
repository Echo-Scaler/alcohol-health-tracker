<?php

declare(strict_types=1);

namespace App\Http\Requests\V1\DailyCheckIn;

use Illuminate\Foundation\Http\FormRequest;

class UpdateDailyCheckInRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    /**
     * @return array<string, array<int, string>>
     */
    public function rules(): array
    {
        return [
            'check_in_date' => ['sometimes', 'date_format:Y-m-d'],
            'mood' => ['sometimes', 'integer', 'min:1', 'max:5'],
            'stress_level' => ['sometimes', 'integer', 'min:1', 'max:5'],
            'energy_level' => ['sometimes', 'integer', 'min:1', 'max:5'],
            'anxiety_level' => ['sometimes', 'integer', 'min:1', 'max:5'],
            'is_alcohol_free_day' => ['sometimes', 'boolean'],
            'note' => ['nullable', 'string', 'max:500'],
        ];
    }
}
