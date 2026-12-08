<?php

declare(strict_types=1);

namespace Tests\Feature\Api\V1;

use App\Models\SleepRecord;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Str;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class SleepRecordApiTest extends TestCase
{
    use RefreshDatabase;

    public function test_unauthenticated_sleep_requests_are_rejected(): void
    {
        $record = SleepRecord::factory()->create();

        $this->getJson('/api/v1/sleep-records')->assertUnauthorized();
        $this->postJson('/api/v1/sleep-records', [])->assertUnauthorized();
        $this->getJson("/api/v1/sleep-records/{$record->id}")->assertUnauthorized();
        $this->putJson("/api/v1/sleep-records/{$record->id}", [])->assertUnauthorized();
        $this->deleteJson("/api/v1/sleep-records/{$record->id}")->assertUnauthorized();
    }

    public function test_store_calculates_duration_server_side_and_ignores_tampered_values(): void
    {
        $user = User::factory()->create();
        $otherUser = User::factory()->create();
        Sanctum::actingAs($user);

        $clientUuid = (string) Str::uuid();

        $response = $this->postJson('/api/v1/sleep-records', [
            'id' => $clientUuid,
            'sleep_start_at' => '2026-12-07T23:30:00Z',
            'sleep_end_at' => '2026-12-08T06:50:00Z',
            'duration_minutes' => 9999,
            'user_id' => $otherUser->id,
            'quality_rating' => 4,
            'note' => 'Restful sleep',
        ]);

        // 7h 20m = 440 minutes
        $response
            ->assertCreated()
            ->assertJsonPath('data.id', $clientUuid)
            ->assertJsonPath('data.duration_minutes', 440)
            ->assertJsonPath('data.quality_rating', 4)
            ->assertJsonPath('data.note', 'Restful sleep');

        $this->assertDatabaseHas('sleep_records', [
            'id' => $clientUuid,
            'user_id' => $user->id,
            'duration_minutes' => 440,
        ]);
    }

    public function test_store_rejects_end_before_start_and_duration_above_1440_minutes(): void
    {
        $user = User::factory()->create();
        Sanctum::actingAs($user);

        $this->postJson('/api/v1/sleep-records', [
            'sleep_start_at' => '2026-12-08T07:00:00Z',
            'sleep_end_at' => '2026-12-08T06:00:00Z',
            'quality_rating' => 6,
        ])
            ->assertUnprocessable()
            ->assertJsonValidationErrors(['sleep_end_at', 'quality_rating']);

        $this->postJson('/api/v1/sleep-records', [
            'sleep_start_at' => '2026-12-06T00:00:00Z',
            'sleep_end_at' => '2026-12-08T01:00:00Z',
        ])
            ->assertUnprocessable()
            ->assertJsonValidationErrors(['sleep_end_at']);
    }

    public function test_user_cannot_access_another_users_sleep_record(): void
    {
        $owner = User::factory()->create();
        $intruder = User::factory()->create();
        $record = SleepRecord::factory()->for($owner)->create();

        Sanctum::actingAs($intruder);

        $this->getJson('/api/v1/sleep-records')->assertOk()->assertJsonCount(0, 'data');
        $this->getJson("/api/v1/sleep-records/{$record->id}")->assertForbidden();
        $this->putJson("/api/v1/sleep-records/{$record->id}", ['quality_rating' => 1])->assertForbidden();
        $this->deleteJson("/api/v1/sleep-records/{$record->id}")->assertForbidden();
    }

    public function test_update_recalculates_duration_and_destroy_soft_deletes(): void
    {
        $user = User::factory()->create();
        $record = SleepRecord::factory()->for($user)->create([
            'sleep_start_at' => '2026-12-07T23:00:00Z',
            'sleep_end_at' => '2026-12-08T06:00:00Z',
            'duration_minutes' => 420,
        ]);

        Sanctum::actingAs($user);

        $this->putJson("/api/v1/sleep-records/{$record->id}", [
            'sleep_end_at' => '2026-12-08T07:00:00Z',
            'duration_minutes' => 1,
        ])
            ->assertOk()
            ->assertJsonPath('data.duration_minutes', 480);

        $this->deleteJson("/api/v1/sleep-records/{$record->id}")->assertNoContent();
        $this->assertSoftDeleted('sleep_records', ['id' => $record->id]);

        $this->getJson('/api/v1/sleep-records')->assertOk()->assertJsonCount(0, 'data');
        $this->getJson('/api/v1/sleep-records?include_deleted=1')->assertOk()->assertJsonCount(1, 'data');
    }
}
