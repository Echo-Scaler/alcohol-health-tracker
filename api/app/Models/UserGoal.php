<?php

declare(strict_types=1);

namespace App\Models;

use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

#[Fillable([
    'user_id',
    'daily_max_standard_drinks',
    'weekly_max_standard_drinks',
    'weekly_alcohol_free_days_target',
    'is_paused',
    'paused_at',
    'currency_code',
    'avg_spend_per_drinking_day',
    'monthly_savings_goal',
])]
class UserGoal extends Model
{
    /**
     * @return array<string, string>
     */
    protected function casts(): array
    {
        return [
            'user_id' => 'integer',
            'daily_max_standard_drinks' => 'float',
            'weekly_max_standard_drinks' => 'float',
            'weekly_alcohol_free_days_target' => 'integer',
            'is_paused' => 'boolean',
            'paused_at' => 'datetime',
            'avg_spend_per_drinking_day' => 'float',
            'monthly_savings_goal' => 'float',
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
