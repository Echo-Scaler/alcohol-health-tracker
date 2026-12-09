<?php

declare(strict_types=1);

namespace App\Models;

use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

#[Fillable([
    'user_id',
    'daily_checkin_enabled',
    'daily_checkin_time',
    'water_reminder_enabled',
    'water_reminder_time',
    'sleep_reminder_enabled',
    'sleep_reminder_time',
    'goal_progress_enabled',
    'goal_progress_time',
])]
class UserReminderSetting extends Model
{
    /**
     * @return array<string, string>
     */
    protected function casts(): array
    {
        return [
            'user_id' => 'integer',
            'daily_checkin_enabled' => 'boolean',
            'water_reminder_enabled' => 'boolean',
            'sleep_reminder_enabled' => 'boolean',
            'goal_progress_enabled' => 'boolean',
        ];
    }

    /**
     * @return BelongsTo<User, $this>
     */
    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }
}
