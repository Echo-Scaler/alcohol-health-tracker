<?php

declare(strict_types=1);

namespace Tests\Feature\Api\V1;

use App\Models\DrinkLog;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Str;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class DrinkLogApiTest extends TestCase
{
    use RefreshDatabase;

    public function test_unauthenticated_requests_are_rejected(): void
    {
        $log = DrinkLog::factory()->create();

        $this->getJson('/api/v1/drink-logs')->assertUnauthorized();
        $this->postJson('/api/v1/drink-logs', [])->assertUnauthorized();
        $this->getJson("/api/v1/drink-logs/{$log->id}")->assertUnauthorized();
        $this->putJson("/api/v1/drink-logs/{$log->id}", [])->assertUnauthorized();
        $this->deleteJson("/api/v1/drink-logs/{$log->id}")->assertUnauthorized();
    }

    public function test_store_calculates_pure_alcohol_server_side_and_ignores_tampered_client_values(): void
    {
        $user = User::factory()->create(['standard_drink_g' => null]);
        $otherUser = User::factory()->create();
        Sanctum::actingAs($user);

        $response = $this->postJson('/api/v1/drink-logs', [
            'drink_name' => '  Craft Lager  ',
            'category' => 'BEER',
            'volume_ml' => 350,
            'abv_percent' => 5.0,
            'pure_alcohol_g' => 999.99,
            'user_id' => $otherUser->id,
            'consumed_at' => '2026-12-08T10:30:00Z',
            'note' => 'Dinner with friends',
        ]);

        // 350 * 5.0 / 100 * 0.789 = 13.8075 -> 13.81g, WHO 10.0g -> 1.38 standard drinks
        $response
            ->assertCreated()
            ->assertJsonPath('data.drink_name', 'Craft Lager')
            ->assertJsonPath('data.category', 'beer')
            ->assertJsonPath('data.volume_ml', 350)
            ->assertJsonPath('data.abv_percent', 5)
            ->assertJsonPath('data.pure_alcohol_g', 13.81)
            ->assertJsonPath('data.standard_drinks', 1.38)
            ->assertJsonPath('data.note', 'Dinner with friends');

        $createdId = $response->json('data.id');
        $this->assertTrue(Str::isUuid($createdId));

        $this->assertDatabaseHas('drink_logs', [
            'id' => $createdId,
            'user_id' => $user->id,
            'pure_alcohol_g' => 13.81,
        ]);
    }

    public function test_store_accepts_client_generated_uuid_for_offline_sync(): void
    {
        $user = User::factory()->create();
        Sanctum::actingAs($user);

        $clientUuid = (string) Str::uuid();

        $response = $this->postJson('/api/v1/drink-logs', [
            'id' => $clientUuid,
            'drink_name' => 'Pinot Noir',
            'category' => 'wine',
            'volume_ml' => 150,
            'abv_percent' => 12.0,
            'consumed_at' => '2026-12-08T12:00:00Z',
        ]);

        // 150 * 12 / 100 * 0.789 = 14.202 -> 14.20g
        $response
            ->assertCreated()
            ->assertJsonPath('data.id', $clientUuid)
            ->assertJsonPath('data.pure_alcohol_g', 14.2);
    }

    public function test_index_returns_only_authenticated_users_logs_and_supports_filters(): void
    {
        $user = User::factory()->create();
        $otherUser = User::factory()->create();

        $olderLog = DrinkLog::factory()->for($user)->create([
            'drink_name' => 'Older Beer',
            'consumed_at' => '2026-12-01T18:00:00Z',
        ]);
        $recentLog = DrinkLog::factory()->for($user)->create([
            'drink_name' => 'Recent Wine',
            'consumed_at' => '2026-12-08T18:00:00Z',
        ]);
        DrinkLog::factory()->for($otherUser)->create([
            'drink_name' => 'Other User Drink',
            'consumed_at' => '2026-12-08T19:00:00Z',
        ]);

        Sanctum::actingAs($user);

        $allResponse = $this->getJson('/api/v1/drink-logs');
        $allResponse->assertOk()->assertJsonCount(2, 'data');
        $this->assertSame($recentLog->id, $allResponse->json('data.0.id'));
        $this->assertSame($olderLog->id, $allResponse->json('data.1.id'));

        $filtered = $this->getJson('/api/v1/drink-logs?from=2026-12-05T00:00:00Z');
        $filtered->assertOk()->assertJsonCount(1, 'data');
        $this->assertSame($recentLog->id, $filtered->json('data.0.id'));
    }

    public function test_user_cannot_view_update_or_delete_another_users_drink_log(): void
    {
        $owner = User::factory()->create();
        $intruder = User::factory()->create();

        $ownerLog = DrinkLog::factory()->for($owner)->create([
            'drink_name' => 'Private Log',
        ]);

        Sanctum::actingAs($intruder);

        $this->getJson("/api/v1/drink-logs/{$ownerLog->id}")->assertForbidden();
        $this->putJson("/api/v1/drink-logs/{$ownerLog->id}", [
            'drink_name' => 'Tampered',
        ])->assertForbidden();
        $this->deleteJson("/api/v1/drink-logs/{$ownerLog->id}")->assertForbidden();

        $this->assertDatabaseHas('drink_logs', [
            'id' => $ownerLog->id,
            'drink_name' => 'Private Log',
            'deleted_at' => null,
        ]);
    }

    public function test_update_recalculates_pure_alcohol_server_side(): void
    {
        $user = User::factory()->create();
        $log = DrinkLog::factory()->for($user)->create([
            'drink_name' => 'Draft Beer',
            'volume_ml' => 350,
            'abv_percent' => 5.0,
            'pure_alcohol_g' => 13.81,
        ]);

        Sanctum::actingAs($user);

        $response = $this->putJson("/api/v1/drink-logs/{$log->id}", [
            'volume_ml' => 500,
            'abv_percent' => 5.0,
            'pure_alcohol_g' => 0.01,
        ]);

        // 500 * 5 / 100 * 0.789 = 19.725 -> 19.73g
        $response
            ->assertOk()
            ->assertJsonPath('data.volume_ml', 500)
            ->assertJsonPath('data.pure_alcohol_g', 19.73)
            ->assertJsonPath('data.standard_drinks', 1.97);

        $this->assertDatabaseHas('drink_logs', [
            'id' => $log->id,
            'pure_alcohol_g' => 19.73,
        ]);
    }

    public function test_destroy_soft_deletes_log_and_supports_include_deleted_sync(): void
    {
        $user = User::factory()->create();
        $log = DrinkLog::factory()->for($user)->create();

        Sanctum::actingAs($user);

        $this->deleteJson("/api/v1/drink-logs/{$log->id}")->assertNoContent();

        $this->assertSoftDeleted('drink_logs', ['id' => $log->id]);

        $this->getJson('/api/v1/drink-logs')
            ->assertOk()
            ->assertJsonCount(0, 'data');

        $this->getJson('/api/v1/drink-logs?include_deleted=1')
            ->assertOk()
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.id', $log->id);
    }

    public function test_store_returns_validation_errors_for_invalid_payload(): void
    {
        $user = User::factory()->create();
        Sanctum::actingAs($user);

        $this->postJson('/api/v1/drink-logs', [
            'id' => 'not-a-uuid',
            'drink_name' => '',
            'category' => 'unknown_type',
            'volume_ml' => 0,
            'abv_percent' => 120.5,
            'consumed_at' => 'not-a-date',
        ])
            ->assertUnprocessable()
            ->assertJsonValidationErrors([
                'id',
                'drink_name',
                'category',
                'volume_ml',
                'abv_percent',
                'consumed_at',
            ]);
    }
}
