<?php

declare(strict_types=1);

namespace App\Http\Requests\V1\Goal;

use Illuminate\Foundation\Http\FormRequest;

class UpsertGoalRequest extends FormRequest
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
            'daily_max_standard_drinks' => ['nullable', 'numeric', 'min:0', 'max:50'],
            'weekly_max_standard_drinks' => ['nullable', 'numeric', 'min:0', 'max:350'],
            'weekly_alcohol_free_days_target' => ['required', 'integer', 'min:0', 'max:7'],
            'is_paused' => ['sometimes', 'boolean'],
            'currency_code' => ['sometimes', 'string', 'in:JPY,USD,MMK,EUR,GBP'],
            'avg_spend_per_drinking_day' => ['sometimes', 'nullable', 'numeric', 'min:0', 'max:10000000'],
            'monthly_savings_goal' => ['sometimes', 'nullable', 'numeric', 'min:0', 'max:100000000'],
        ];
    }
}
