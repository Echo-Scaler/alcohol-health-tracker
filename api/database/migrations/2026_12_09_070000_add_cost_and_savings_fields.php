<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('drink_logs', function (Blueprint $table): void {
            $table->decimal('cost_amount', 10, 2)->nullable()->after('pure_alcohol_g');
        });

        Schema::table('user_goals', function (Blueprint $table): void {
            $table->string('currency_code', 8)->default('JPY')->after('paused_at');
            $table->decimal('avg_spend_per_drinking_day', 10, 2)->nullable()->after('currency_code');
            $table->decimal('monthly_savings_goal', 12, 2)->nullable()->after('avg_spend_per_drinking_day');
        });
    }

    public function down(): void
    {
        Schema::table('drink_logs', function (Blueprint $table): void {
            $table->dropColumn('cost_amount');
        });

        Schema::table('user_goals', function (Blueprint $table): void {
            $table->dropColumn([
                'currency_code',
                'avg_spend_per_drinking_day',
                'monthly_savings_goal',
            ]);
        });
    }
};
