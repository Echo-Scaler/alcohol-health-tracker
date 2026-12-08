<?php

declare(strict_types=1);

namespace App\Models;

use Database\Factories\HeartRateRecordFactory;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\SoftDeletes;

#[Fillable([
    'id',
    'user_id',
    'bpm',
    'context',
    'measured_at',
    'note',
])]
class HeartRateRecord extends Model
{
    /** @use HasFactory<HeartRateRecordFactory> */
    use HasFactory, HasUuids, SoftDeletes;

    public const CONTEXTS = [
        'resting',
        'waking',
        'post_drink',
        'other',
    ];

    /**
     * @return array<string, string>
     */
    protected function casts(): array
    {
        return [
            'user_id' => 'integer',
            'bpm' => 'integer',
            'measured_at' => 'datetime',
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
