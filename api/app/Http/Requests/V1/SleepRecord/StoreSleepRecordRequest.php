<?php

declare(strict_types=1);

namespace App\Http\Requests\V1\SleepRecord;

use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Support\Carbon;
use Illuminate\Validation\Validator;

class StoreSleepRecordRequest extends FormRequest
{
    public function authorize(): bool
    {
        return $this->user() !== null;
    }

    /**
     * @return array<string, mixed>
     */
    public function rules(): array
    {
        return [
            'id' => ['sometimes', 'uuid', 'unique:sleep_records,id'],
            'sleep_start_at' => ['required', 'date'],
            'sleep_end_at' => ['required', 'date', 'after:sleep_start_at'],
            'quality_rating' => ['sometimes', 'nullable', 'integer', 'min:1', 'max:5'],
            'note' => ['sometimes', 'nullable', 'string', 'max:500'],
        ];
    }

    /**
     * @return array<int, callable(Validator): void>
     */
    public function after(): array
    {
        return [
            function (Validator $validator): void {
                if ($validator->errors()->hasAny(['sleep_start_at', 'sleep_end_at'])) {
                    return;
                }

                $start = Carbon::parse((string) $this->input('sleep_start_at'))->utc();
                $end = Carbon::parse((string) $this->input('sleep_end_at'))->utc();
                $minutes = (int) round($start->diffInMinutes($end, false));

                if ($minutes < 1 || $minutes > 1440) {
                    $validator->errors()->add(
                        'sleep_end_at',
                        'Sleep duration must be between 1 and 1440 minutes.',
                    );
                }
            },
        ];
    }
}
