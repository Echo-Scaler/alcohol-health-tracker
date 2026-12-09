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
    'quantity',
    'unit_label',
    'abv_percent',
    'pure_alcohol_g',
    'cost_amount',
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
        'whisky',
        'spirits',
        'cocktail',
        'sake',
        'shochu',
        'other',
    ];

    public const UNIT_LABELS = [
        'bottle',
        'can',
        'glass',
        'cup',
        'shot',
        'serving',
    ];

    /**
     * @return array<string, string>
     */
    protected function casts(): array
    {
        return [
            'user_id' => 'integer',
            'volume_ml' => 'integer',
            'quantity' => 'integer',
            'abv_percent' => 'float',
            'pure_alcohol_g' => 'float',
            'cost_amount' => 'float',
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
