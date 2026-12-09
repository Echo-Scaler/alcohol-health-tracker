<?php

declare(strict_types=1);

namespace App\Models;

use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\SoftDeletes;

#[Fillable([
    'id',
    'user_id',
    'check_in_date',
    'mood',
    'stress_level',
    'energy_level',
    'anxiety_level',
    'is_alcohol_free_day',
    'note',
])]
class DailyCheckIn extends Model
{
    use HasUuids, SoftDeletes;

    /**
     * @return array<string, string>
     */
    protected function casts(): array
    {
        return [
            'user_id' => 'integer',
            'check_in_date' => 'date:Y-m-d',
            'mood' => 'integer',
            'stress_level' => 'integer',
            'energy_level' => 'integer',
            'anxiety_level' => 'integer',
            'is_alcohol_free_day' => 'boolean',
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
