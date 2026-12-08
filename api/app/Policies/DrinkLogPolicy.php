<?php

declare(strict_types=1);

namespace App\Policies;

use App\Models\DrinkLog;
use App\Models\User;

class DrinkLogPolicy
{
    public function viewAny(User $user): bool
    {
        return true;
    }

    public function view(User $user, DrinkLog $drinkLog): bool
    {
        return $drinkLog->user_id === $user->id;
    }

    public function create(User $user): bool
    {
        return true;
    }

    public function update(User $user, DrinkLog $drinkLog): bool
    {
        return $drinkLog->user_id === $user->id;
    }

    public function delete(User $user, DrinkLog $drinkLog): bool
    {
        return $drinkLog->user_id === $user->id;
    }
}
