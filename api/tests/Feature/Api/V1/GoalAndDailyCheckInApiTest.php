<?php

declare(strict_types=1);

namespace Tests\Feature\Api\V1;

use App\Models\DailyCheckIn;
use App\Models\User;
use App\Models\UserGoal;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Str;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class GoalAndDailyCheckInApiTest extends TestCase
{
    use RefreshDatabase;

    public function test_unauthenticated_requests_are_rejected(): void
    {
        $this->getJson('/api/v1/goals')->assertUnauthorized();
        $this->putJson('/api/v1/goals', [])->assertUnauthorized();
        $this->getJson('/api/v1/daily-check-ins')->assertUnauthorized();
        $this->postJson('/api/v1/daily-check-ins', [])->assertUnauthorized();
    }

    public function test_user_can_upsert_pause_and_resume_personal_goal(): void
    {
        $user = User::factory()->create();
        Sanctum::actingAs($user);

        $this->getJson('/api/v1/goals')
            ->assertOk()
            ->assertExactJson(['data' => null]);

        $this->putJson('/api/v1/goals', [
            'daily_max_standard_drinks' => 2.0,
            'weekly_max_standard_drinks' => 10.0,
            'weekly_alcohol_free_days_target' => 3,
            'is_paused' => false,
        ])
            ->assertOk()
            ->assertJsonPath('data.daily_max_standard_drinks', 2)
            ->assertJsonPath('data.weekly_max_standard_drinks', 10)
            ->assertJsonPath('data.weekly_alcohol_free_days_target', 3)
            ->assertJsonPath('data.is_paused', false)
            ->assertJsonPath('data.paused_at', null);

        // Pause goal -> paused_at populated
        $pauseResponse = $this->putJson('/api/v1/goals', [
            'daily_max_standard_drinks' => 2.0,
            'weekly_max_standard_drinks' => 10.0,
            'weekly_alcohol_free_days_target' => 3,
            'is_paused' => true,
        ])->assertOk();

        $pauseResponse->assertJsonPath('data.is_paused', true);
        $this->assertNotNull($pauseResponse->json('data.paused_at'));

        // Resume goal -> paused_at cleared
        $this->putJson('/api/v1/goals', [
            'daily_max_standard_drinks' => 1.5,
            'weekly_max_standard_drinks' => null,
            'weekly_alcohol_free_days_target' => 4,
            'is_paused' => false,
        ])
            ->assertOk()
            ->assertJsonPath('data.daily_max_standard_drinks', 1.5)
            ->assertJsonPath('data.weekly_max_standard_drinks', null)
            ->assertJsonPath('data.weekly_alcohol_free_days_target', 4)
            ->assertJsonPath('data.is_paused', false)
            ->assertJsonPath('data.paused_at', null);
    }

    public function test_goal_validation_rejects_invalid_targets(): void
    {
        $user = User::factory()->create();
        Sanctum::actingAs($user);

        $this->putJson('/api/v1/goals', [
            'daily_max_standard_drinks' => -1,
            'weekly_max_standard_drinks' => 500,
            'weekly_alcohol_free_days_target' => 8,
        ])
            ->assertUnprocessable()
            ->assertJsonValidationErrors([
                'daily_max_standard_drinks',
                'weekly_max_standard_drinks',
                'weekly_alcohol_free_days_target',
            ]);
    }

    public function test_user_can_crud_daily_check_ins_and_sync_soft_deletes(): void
    {
        $user = User::factory()->create();
        Sanctum::actingAs($user);

        $clientId = (string) Str::uuid();

        $this->postJson('/api/v1/daily-check-ins', [
            'id' => $clientId,
            'check_in_date' => '2026-12-09',
            'mood' => 4,
            'stress_level' => 2,
            'energy_level' => 4,
            'anxiety_level' => 1,
            'is_alcohol_free_day' => true,
            'note' => 'Felt rested and clear-headed today.',
        ])
            ->assertCreated()
            ->assertJsonPath('data.id', $clientId)
            ->assertJsonPath('data.check_in_date', '2026-12-09')
            ->assertJsonPath('data.mood', 4)
            ->assertJsonPath('data.stress_level', 2)
            ->assertJsonPath('data.energy_level', 4)
            ->assertJsonPath('data.anxiety_level', 1)
            ->assertJsonPath('data.is_alcohol_free_day', true);

        $this->patchJson("/api/v1/daily-check-ins/{$clientId}", [
            'mood' => 5,
            'energy_level' => 5,
            'note' => 'Evening walk helped even more.',
        ])
            ->assertOk()
            ->assertJsonPath('data.mood', 5)
            ->assertJsonPath('data.energy_level', 5)
            ->assertJsonPath('data.note', 'Evening walk helped even more.');

        $this->deleteJson("/api/v1/daily-check-ins/{$clientId}")
            ->assertNoContent();

        $this->getJson('/api/v1/daily-check-ins')
            ->assertOk()
            ->assertJsonCount(0, 'data');

        $this->getJson('/api/v1/daily-check-ins?include_deleted=1')
            ->assertOk()
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.id', $clientId);
    }

    public function test_daily_check_in_validation_enforces_scale_bounds(): void
    {
        $user = User::factory()->create();
        Sanctum::actingAs($user);

        $this->postJson('/api/v1/daily-check-ins', [
            'check_in_date' => '09-12-2026',
            'mood' => 0,
            'stress_level' => 6,
            'energy_level' => 3,
            'anxiety_level' => 9,
        ])
            ->assertUnprocessable()
            ->assertJsonValidationErrors([
                'check_in_date',
                'mood',
                'stress_level',
                'anxiety_level',
            ]);
    }

    public function test_user_cannot_access_another_users_daily_check_in(): void
    {
        $owner = User::factory()->create();
        $intruder = User::factory()->create();

        $checkIn = DailyCheckIn::create([
            'user_id' => $owner->id,
            'check_in_date' => '2026-12-09',
            'mood' => 3,
            'stress_level' => 3,
            'energy_level' => 3,
            'anxiety_level' => 2,
            'is_alcohol_free_day' => true,
        ]);

        Sanctum::actingAs($intruder);

        $this->getJson('/api/v1/daily-check-ins')
            ->assertOk()
            ->assertJsonCount(0, 'data');

        $this->getJson("/api/v1/daily-check-ins/{$checkIn->id}")->assertForbidden();
        $this->patchJson("/api/v1/daily-check-ins/{$checkIn->id}", ['mood' => 1])->assertForbidden();
        $this->deleteJson("/api/v1/daily-check-ins/{$checkIn->id}")->assertForbidden();
    }

    public function test_export_and_account_deletion_include_goals_and_check_ins(): void
    {
        $user = User::factory()->create([
            'password' => 'SecretPass123!',
        ]);
        Sanctum::actingAs($user);

        UserGoal::create([
            'user_id' => $user->id,
            'daily_max_standard_drinks' => 2.0,
            'weekly_max_standard_drinks' => 8.0,
            'weekly_alcohol_free_days_target' => 3,
            'is_paused' => false,
        ]);

        $checkIn = DailyCheckIn::create([
            'user_id' => $user->id,
            'check_in_date' => '2026-12-09',
            'mood' => 4,
            'stress_level' => 2,
            'energy_level' => 4,
            'anxiety_level' => 2,
            'is_alcohol_free_day' => true,
        ]);

        $this->getJson('/api/v1/export')
            ->assertOk()
            ->assertJsonPath('goal.weekly_alcohol_free_days_target', 3)
            ->assertJsonPath('daily_check_ins.0.id', $checkIn->id);

        $this->deleteJson('/api/v1/auth/account', [
            'current_password' => 'SecretPass123!',
        ])->assertOk();

        $this->assertDatabaseMissing('user_goals', ['user_id' => $user->id]);
        $this->assertDatabaseMissing('daily_check_ins', ['id' => $checkIn->id]);
    }
}
