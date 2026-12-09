<?php

declare(strict_types=1);

namespace App\Http\Resources\V1;

use App\Models\UserReminderSetting;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * @mixin UserReminderSetting
 */
class UserReminderSettingResource extends JsonResource
{
    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        return [
            'daily_checkin_enabled' => (bool) $this->daily_checkin_enabled,
            'daily_checkin_time' => (string) $this->daily_checkin_time,
            'water_reminder_enabled' => (bool) $this->water_reminder_enabled,
            'water_reminder_time' => (string) $this->water_reminder_time,
            'sleep_reminder_enabled' => (bool) $this->sleep_reminder_enabled,
            'sleep_reminder_time' => (string) $this->sleep_reminder_time,
            'goal_progress_enabled' => (bool) $this->goal_progress_enabled,
            'goal_progress_time' => (string) $this->goal_progress_time,
            'updated_at' => $this->updated_at?->toIso8601String(),
        ];
    }
}
