<?php

declare(strict_types=1);

namespace App\Http\Requests\V1\Settings;

use Illuminate\Foundation\Http\FormRequest;

class UpsertReminderSettingsRequest extends FormRequest
{
    public function authorize(): bool
    {
        return $this->user() !== null;
    }

    /**
     * @return array<string, array<int, string>>
     */
    public function rules(): array
    {
        $timeRule = 'regex:/^([01]\d|2[0-3]):[0-5]\d$/';

        return [
            'daily_checkin_enabled' => ['required', 'boolean'],
            'daily_checkin_time' => ['required', 'string', $timeRule],
            'water_reminder_enabled' => ['required', 'boolean'],
            'water_reminder_time' => ['required', 'string', $timeRule],
            'sleep_reminder_enabled' => ['required', 'boolean'],
            'sleep_reminder_time' => ['required', 'string', $timeRule],
            'goal_progress_enabled' => ['required', 'boolean'],
            'goal_progress_time' => ['required', 'string', $timeRule],
        ];
    }
}
