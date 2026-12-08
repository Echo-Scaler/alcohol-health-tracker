<?php

declare(strict_types=1);

namespace App\Http\Requests\V1\SleepRecord;

use App\Models\SleepRecord;
use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Support\Carbon;
use Illuminate\Validation\Validator;

class UpdateSleepRecordRequest extends FormRequest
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
            'sleep_start_at' => ['sometimes', 'required', 'date'],
            'sleep_end_at' => ['sometimes', 'required', 'date'],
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

                /** @var SleepRecord|null $existing */
                $existing = $this->route('sleep_record');
                $startRaw = $this->input('sleep_start_at') ?? $existing?->sleep_start_at;
                $endRaw = $this->input('sleep_end_at') ?? $existing?->sleep_end_at;

                if ($startRaw === null || $endRaw === null) {
                    return;
                }

                $start = $startRaw instanceof Carbon ? $startRaw->copy()->utc() : Carbon::parse((string) $startRaw)->utc();
                $end = $endRaw instanceof Carbon ? $endRaw->copy()->utc() : Carbon::parse((string) $endRaw)->utc();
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
