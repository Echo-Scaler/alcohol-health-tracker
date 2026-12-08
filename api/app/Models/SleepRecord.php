<?php

declare(strict_types=1);

namespace App\Models;

use Database\Factories\SleepRecordFactory;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\SoftDeletes;

#[Fillable([
    'id',
    'user_id',
    'sleep_start_at',
    'sleep_end_at',
    'duration_minutes',
    'quality_rating',
    'note',
])]
class SleepRecord extends Model
{
    /** @use HasFactory<SleepRecordFactory> */
    use HasFactory, HasUuids, SoftDeletes;

    /**
     * @return array<string, string>
     */
    protected function casts(): array
    {
        return [
            'user_id' => 'integer',
            'sleep_start_at' => 'datetime',
            'sleep_end_at' => 'datetime',
            'duration_minutes' => 'integer',
            'quality_rating' => 'integer',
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
