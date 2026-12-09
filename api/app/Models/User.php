<?php

declare(strict_types=1);

namespace App\Models;

use Database\Factories\UserFactory;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Attributes\Hidden;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Relations\BelongsToMany;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\Relations\HasOne;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Notifications\Notifiable;
use Illuminate\Support\Facades\Storage;
use Laravel\Sanctum\HasApiTokens;

#[Fillable([
    'name',
    'email',
    'password',
    'timezone',
    'locale',
    'privacy_consent_version',
    'privacy_consent_accepted_at',
    'analytics_opt_in',
    'standard_drink_g',
    'age',
    'avatar_path',
])]
#[Hidden(['password', 'remember_token'])]
class User extends Authenticatable
{
    /** @use HasFactory<UserFactory> */
    use HasApiTokens, HasFactory, Notifiable;

    /**
     * Get the attributes that should be cast.
     *
     * @return array<string, string>
     */
    protected function casts(): array
    {
        return [
            'email_verified_at' => 'datetime',
            'password' => 'hashed',
            'standard_drink_g' => 'float',
            'age' => 'integer',
            'privacy_consent_accepted_at' => 'datetime',
            'analytics_opt_in' => 'boolean',
        ];
    }

    /**
     * @return HasMany<DrinkLog, $this>
     */
    public function drinkLogs(): HasMany
    {
        return $this->hasMany(DrinkLog::class);
    }

    /**
     * @return HasMany<SleepRecord, $this>
     */
    public function sleepRecords(): HasMany
    {
        return $this->hasMany(SleepRecord::class);
    }

    /**
     * @return HasMany<HeartRateRecord, $this>
     */
    public function heartRateRecords(): HasMany
    {
        return $this->hasMany(HeartRateRecord::class);
    }

    /**
     * @return HasOne<UserGoal, $this>
     */
    public function goal(): HasOne
    {
        return $this->hasOne(UserGoal::class);
    }

    /**
     * @return HasOne<UserReminderSetting, $this>
     */
    public function reminderSetting(): HasOne
    {
        return $this->hasOne(UserReminderSetting::class);
    }

    /**
     * @return HasMany<DailyCheckIn, $this>
     */
    public function dailyCheckIns(): HasMany
    {
        return $this->hasMany(DailyCheckIn::class);
    }

    /**
     * @return HasMany<DrinkCatalogItem, $this>
     */
    public function customDrinkCatalogItems(): HasMany
    {
        return $this->hasMany(DrinkCatalogItem::class);
    }

    /**
     * @return BelongsToMany<DrinkCatalogItem, $this>
     */
    public function favoriteDrinks(): BelongsToMany
    {
        return $this->belongsToMany(DrinkCatalogItem::class, 'user_favorite_drinks', 'user_id', 'drink_catalog_item_id')
            ->withTimestamps();
    }

    /**
     * Resolve the effective standard drink gram constant for this user,
     * falling back to the configured WHO default (10.0g).
     */
    public function effectiveStandardDrinkGrams(): float
    {
        if ($this->standard_drink_g !== null && $this->standard_drink_g > 0) {
            return (float) $this->standard_drink_g;
        }

        return (float) config('health.standard_drink_grams', 10.0);
    }

    /**
     * Resolve the public URL for the user's uploaded avatar, if present.
     */
    public function avatarUrl(): ?string
    {
        if (! is_string($this->avatar_path) || $this->avatar_path === '') {
            return null;
        }

        return Storage::disk('public')->url($this->avatar_path);
    }
}
