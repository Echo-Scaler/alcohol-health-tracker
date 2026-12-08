<?php

declare(strict_types=1);

namespace App\Models;

use Database\Factories\DrinkLogFactory;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\SoftDeletes;

#[Fillable([
    'id',
    'user_id',
    'drink_name',
    'category',
    'volume_ml',
    'abv_percent',
    'pure_alcohol_g',
    'consumed_at',
    'note',
])]
class DrinkLog extends Model
{
    /** @use HasFactory<DrinkLogFactory> */
    use HasFactory, HasUuids, SoftDeletes;

    public const CATEGORIES = [
        'beer',
        'wine',
        'spirits',
        'cocktail',
        'sake',
        'other',
    ];

    /**
     * @return array<string, string>
     */
    protected function casts(): array
    {
        return [
            'user_id' => 'integer',
            'volume_ml' => 'integer',
            'abv_percent' => 'float',
            'pure_alcohol_g' => 'float',
            'consumed_at' => 'datetime',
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
