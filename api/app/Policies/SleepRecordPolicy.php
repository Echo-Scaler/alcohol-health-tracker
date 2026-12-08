<?php

declare(strict_types=1);

namespace App\Policies;

use App\Models\SleepRecord;
use App\Models\User;

class SleepRecordPolicy
{
    public function viewAny(User $user): bool
    {
        return true;
    }

    public function view(User $user, SleepRecord $sleepRecord): bool
    {
        return $sleepRecord->user_id === $user->id;
    }

    public function create(User $user): bool
    {
        return true;
    }

    public function update(User $user, SleepRecord $sleepRecord): bool
    {
        return $sleepRecord->user_id === $user->id;
    }

    public function delete(User $user, SleepRecord $sleepRecord): bool
    {
        return $sleepRecord->user_id === $user->id;
    }
}
