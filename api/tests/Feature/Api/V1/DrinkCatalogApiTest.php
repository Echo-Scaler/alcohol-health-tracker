<?php

declare(strict_types=1);

namespace Tests\Feature\Api\V1;

use App\Models\DrinkCatalogItem;
use App\Models\User;
use Database\Seeders\DrinkCatalogSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class DrinkCatalogApiTest extends TestCase
{
    use RefreshDatabase;

    public function test_unauthenticated_user_cannot_access_drink_catalog(): void
    {
        $this->getJson('/api/v1/drink-catalog')->assertUnauthorized();
        $this->getJson('/api/v1/drink-catalog/barcode/4901004006714')->assertUnauthorized();
    }

    public function test_user_can_search_filter_and_lookup_seeded_drinks_by_barcode(): void
    {
        $this->seed(DrinkCatalogSeeder::class);

        $user = User::factory()->create();
        Sanctum::actingAs($user);

        // Search by brand
        $this->getJson('/api/v1/drink-catalog?q=Asahi')
            ->assertOk()
            ->assertJsonFragment(['name' => 'Asahi Super Dry', 'brand' => 'Asahi']);

        // Filter by category (whisky & shochu)
        $whiskyResponse = $this->getJson('/api/v1/drink-catalog?category=whisky')
            ->assertOk();
        $this->assertNotEmpty($whiskyResponse->json('data'));
        foreach ($whiskyResponse->json('data') as $item) {
            $this->assertSame('whisky', $item['category']);
        }

        // Filter by ABV range
        $lowAbvResponse = $this->getJson('/api/v1/drink-catalog?max_abv=5.0')
            ->assertOk();
        $this->assertNotEmpty($lowAbvResponse->json('data'));
        foreach ($lowAbvResponse->json('data') as $item) {
            $this->assertLessThanOrEqual(5.0, (float) $item['abv_percent']);
        }

        // Barcode lookup hit
        $this->getJson('/api/v1/drink-catalog/barcode/4901004006714')
            ->assertOk()
            ->assertJsonPath('data.name', 'Asahi Super Dry')
            ->assertJsonPath('data.default_volume_ml', 350)
            ->assertJsonPath('data.abv_percent', 5);

        // Barcode lookup miss
        $this->getJson('/api/v1/drink-catalog/barcode/9999999999999')
            ->assertNotFound()
            ->assertJsonPath('barcode', '9999999999999');
    }

    public function test_user_can_create_favorite_and_delete_custom_drink_with_owner_scoping(): void
    {
        $this->seed(DrinkCatalogSeeder::class);

        $owner = User::factory()->create();
        $other = User::factory()->create();

        Sanctum::actingAs($owner);

        // Create custom drink
        $createResponse = $this->postJson('/api/v1/drink-catalog', [
            'name' => 'My Craft Yuzu Ale',
            'brand' => 'Kyoto Brew',
            'category' => 'beer',
            'default_volume_ml' => 350,
            'default_unit_label' => 'can',
            'abv_percent' => 5.5,
            'barcode' => '4999000111222',
        ])->assertCreated()
            ->assertJsonPath('data.name', 'My Craft Yuzu Ale')
            ->assertJsonPath('data.is_custom', true);

        $customId = (string) $createResponse->json('data.id');

        // Barcode lookup finds owner's custom drink
        $this->getJson('/api/v1/drink-catalog/barcode/4999000111222')
            ->assertOk()
            ->assertJsonPath('data.id', $customId);

        // Toggle favorite on -> true
        $this->postJson("/api/v1/drink-catalog/{$customId}/favorite")
            ->assertOk()
            ->assertJsonPath('is_favorite', true);

        // Favorites-only filter returns the item
        $this->getJson('/api/v1/drink-catalog?favorites_only=1')
            ->assertOk()
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.id', $customId)
            ->assertJsonPath('data.0.is_favorite', true);

        // Toggle favorite off -> false
        $this->postJson("/api/v1/drink-catalog/{$customId}/favorite")
            ->assertOk()
            ->assertJsonPath('is_favorite', false);

        // Cannot delete system seeded item
        $systemItem = DrinkCatalogItem::query()->whereNull('user_id')->firstOrFail();
        $this->deleteJson("/api/v1/drink-catalog/{$systemItem->id}")
            ->assertForbidden();

        // Another user cannot view/favorite/delete owner's custom drink
        Sanctum::actingAs($other);
        $this->getJson('/api/v1/drink-catalog/barcode/4999000111222')
            ->assertNotFound();
        $this->postJson("/api/v1/drink-catalog/{$customId}/favorite")
            ->assertForbidden();
        $this->deleteJson("/api/v1/drink-catalog/{$customId}")
            ->assertForbidden();

        // Owner can delete own custom drink
        Sanctum::actingAs($owner);
        $this->deleteJson("/api/v1/drink-catalog/{$customId}")
            ->assertNoContent();
    }

    public function test_validation_rejects_invalid_custom_drink_payload(): void
    {
        $user = User::factory()->create();
        Sanctum::actingAs($user);

        $this->postJson('/api/v1/drink-catalog', [
            'name' => '',
            'category' => 'invalid_cat',
            'default_volume_ml' => 0,
            'abv_percent' => 120,
        ])->assertUnprocessable()
            ->assertJsonValidationErrors(['name', 'category', 'default_volume_ml', 'abv_percent']);
    }
}
