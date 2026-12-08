<?php

declare(strict_types=1);

namespace App\Policies;

use App\Models\HeartRateRecord;
use App\Models\User;

class HeartRateRecordPolicy
{
    public function viewAny(User $user): bool
    {
        return true;
    }

    public function view(User $user, HeartRateRecord $heartRateRecord): bool
    {
        return $heartRateRecord->user_id === $user->id;
    }

    public function create(User $user): bool
    {
        return true;
    }

    public function update(User $user, HeartRateRecord $heartRateRecord): bool
    {
        return $heartRateRecord->user_id === $user->id;
    }

    public function delete(User $user, HeartRateRecord $heartRateRecord): bool
    {
        return $heartRateRecord->user_id === $user->id;
    }
}
