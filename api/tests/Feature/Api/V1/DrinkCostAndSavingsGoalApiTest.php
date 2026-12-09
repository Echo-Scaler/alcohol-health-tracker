<?php

declare(strict_types=1);

namespace Tests\Feature\Api\V1;

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class DrinkCostAndSavingsGoalApiTest extends TestCase
{
    use RefreshDatabase;

    public function test_drink_log_persists_and_updates_optional_cost_amount(): void
    {
        $user = User::factory()->create();
        Sanctum::actingAs($user);

        $createResponse = $this->postJson('/api/v1/drink-logs', [
            'drink_name' => 'Asahi Super Dry',
            'category' => 'beer',
            'volume_ml' => 350,
            'quantity' => 2,
            'unit_label' => 'can',
            'abv_percent' => 5.0,
            'cost_amount' => 540.5,
            'consumed_at' => now()->toIso8601String(),
        ])->assertCreated()
            ->assertJsonPath('data.cost_amount', 540.5);

        $id = (string) $createResponse->json('data.id');

        $this->patchJson("/api/v1/drink-logs/{$id}", [
            'cost_amount' => 600,
        ])->assertOk()
            ->assertJsonPath('data.cost_amount', 600);

        $this->postJson('/api/v1/drink-logs', [
            'drink_name' => 'Invalid Cost Beer',
            'category' => 'beer',
            'volume_ml' => 350,
            'abv_percent' => 5.0,
            'cost_amount' => -10,
            'consumed_at' => now()->toIso8601String(),
        ])->assertUnprocessable()
            ->assertJsonValidationErrors(['cost_amount']);
    }

    public function test_goal_persists_financial_savings_settings(): void
    {
        $user = User::factory()->create();
        Sanctum::actingAs($user);

        $this->putJson('/api/v1/goals', [
            'daily_max_standard_drinks' => 2.0,
            'weekly_max_standard_drinks' => 10.0,
            'weekly_alcohol_free_days_target' => 3,
            'currency_code' => 'JPY',
            'avg_spend_per_drinking_day' => 1500,
            'monthly_savings_goal' => 15000,
        ])->assertOk()
            ->assertJsonPath('data.currency_code', 'JPY')
            ->assertJsonPath('data.avg_spend_per_drinking_day', 1500)
            ->assertJsonPath('data.monthly_savings_goal', 15000);

        $this->putJson('/api/v1/goals', [
            'daily_max_standard_drinks' => 2.0,
            'weekly_max_standard_drinks' => 10.0,
            'weekly_alcohol_free_days_target' => 3,
            'currency_code' => 'INVALID',
            'monthly_savings_goal' => -500,
        ])->assertUnprocessable()
            ->assertJsonValidationErrors(['currency_code', 'monthly_savings_goal']);
    }
}
