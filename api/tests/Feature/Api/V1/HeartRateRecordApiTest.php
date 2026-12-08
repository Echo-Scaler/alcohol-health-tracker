<?php

declare(strict_types=1);

namespace Tests\Feature\Api\V1;

use App\Models\HeartRateRecord;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Str;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class HeartRateRecordApiTest extends TestCase
{
    use RefreshDatabase;

    public function test_unauthenticated_heart_rate_requests_are_rejected(): void
    {
        $record = HeartRateRecord::factory()->create();

        $this->getJson('/api/v1/heart-rate-records')->assertUnauthorized();
        $this->postJson('/api/v1/heart-rate-records', [])->assertUnauthorized();
        $this->getJson("/api/v1/heart-rate-records/{$record->id}")->assertUnauthorized();
        $this->putJson("/api/v1/heart-rate-records/{$record->id}", [])->assertUnauthorized();
        $this->deleteJson("/api/v1/heart-rate-records/{$record->id}")->assertUnauthorized();
    }

    public function test_store_creates_heart_rate_record_with_client_uuid_and_owner_scope(): void
    {
        $user = User::factory()->create();
        $otherUser = User::factory()->create();
        Sanctum::actingAs($user);

        $clientUuid = (string) Str::uuid();

        $response = $this->postJson('/api/v1/heart-rate-records', [
            'id' => $clientUuid,
            'bpm' => 62,
            'context' => 'RESTING',
            'measured_at' => '2026-12-08T07:05:00Z',
            'user_id' => $otherUser->id,
            'note' => 'Morning check',
        ]);

        $response
            ->assertCreated()
            ->assertJsonPath('data.id', $clientUuid)
            ->assertJsonPath('data.bpm', 62)
            ->assertJsonPath('data.context', 'resting')
            ->assertJsonPath('data.note', 'Morning check');

        $this->assertDatabaseHas('heart_rate_records', [
            'id' => $clientUuid,
            'user_id' => $user->id,
            'bpm' => 62,
        ]);
    }

    public function test_store_validates_bpm_bounds_and_context(): void
    {
        $user = User::factory()->create();
        Sanctum::actingAs($user);

        $this->postJson('/api/v1/heart-rate-records', [
            'bpm' => 25,
            'context' => 'invalid_context',
            'measured_at' => 'not-a-date',
        ])
            ->assertUnprocessable()
            ->assertJsonValidationErrors(['bpm', 'context', 'measured_at']);

        $this->postJson('/api/v1/heart-rate-records', [
            'bpm' => 260,
            'context' => 'resting',
            'measured_at' => '2026-12-08T07:05:00Z',
        ])
            ->assertUnprocessable()
            ->assertJsonValidationErrors(['bpm']);
    }

    public function test_user_cannot_access_another_users_heart_rate_record(): void
    {
        $owner = User::factory()->create();
        $intruder = User::factory()->create();
        $record = HeartRateRecord::factory()->for($owner)->create();

        Sanctum::actingAs($intruder);

        $this->getJson('/api/v1/heart-rate-records')->assertOk()->assertJsonCount(0, 'data');
        $this->getJson("/api/v1/heart-rate-records/{$record->id}")->assertForbidden();
        $this->putJson("/api/v1/heart-rate-records/{$record->id}", ['bpm' => 70])->assertForbidden();
        $this->deleteJson("/api/v1/heart-rate-records/{$record->id}")->assertForbidden();
    }

    public function test_update_and_soft_delete_with_include_deleted_sync(): void
    {
        $user = User::factory()->create();
        $record = HeartRateRecord::factory()->for($user)->create([
            'bpm' => 62,
            'context' => 'resting',
        ]);

        Sanctum::actingAs($user);

        $this->putJson("/api/v1/heart-rate-records/{$record->id}", [
            'bpm' => 74,
            'context' => 'post_drink',
        ])
            ->assertOk()
            ->assertJsonPath('data.bpm', 74)
            ->assertJsonPath('data.context', 'post_drink');

        $this->deleteJson("/api/v1/heart-rate-records/{$record->id}")->assertNoContent();
        $this->assertSoftDeleted('heart_rate_records', ['id' => $record->id]);

        $this->getJson('/api/v1/heart-rate-records')->assertOk()->assertJsonCount(0, 'data');
        $this->getJson('/api/v1/heart-rate-records?include_deleted=1')->assertOk()->assertJsonCount(1, 'data');
    }
}
