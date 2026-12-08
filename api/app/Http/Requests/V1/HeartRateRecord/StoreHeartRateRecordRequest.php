<?php

declare(strict_types=1);

namespace App\Http\Requests\V1\HeartRateRecord;

use App\Models\HeartRateRecord;
use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class StoreHeartRateRecordRequest extends FormRequest
{
    public function authorize(): bool
    {
        return $this->user() !== null;
    }

    protected function prepareForValidation(): void
    {
        if (is_string($this->input('context'))) {
            $this->merge([
                'context' => strtolower(trim($this->input('context'))),
            ]);
        }
    }

    /**
     * @return array<string, mixed>
     */
    public function rules(): array
    {
        return [
            'id' => ['sometimes', 'uuid', 'unique:heart_rate_records,id'],
            'bpm' => ['required', 'integer', 'min:30', 'max:250'],
            'context' => ['sometimes', 'string', Rule::in(HeartRateRecord::CONTEXTS)],
            'measured_at' => ['required', 'date'],
            'note' => ['sometimes', 'nullable', 'string', 'max:500'],
        ];
    }
}
