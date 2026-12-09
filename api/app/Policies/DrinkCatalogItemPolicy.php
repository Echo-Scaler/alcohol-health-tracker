<?php

declare(strict_types=1);

namespace App\Policies;

use App\Models\DrinkCatalogItem;
use App\Models\User;

class DrinkCatalogItemPolicy
{
    public function view(User $user, DrinkCatalogItem $item): bool
    {
        return $item->user_id === null || $item->user_id === $user->id;
    }

    public function update(User $user, DrinkCatalogItem $item): bool
    {
        return $item->user_id !== null && $item->user_id === $user->id;
    }

    public function delete(User $user, DrinkCatalogItem $item): bool
    {
        return $item->user_id !== null && $item->user_id === $user->id;
    }
}
