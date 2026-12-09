<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('users', function (Blueprint $table): void {
            $table->string('locale', 8)->default('en')->after('timezone');
            $table->string('privacy_consent_version', 20)->nullable()->after('locale');
            $table->timestamp('privacy_consent_accepted_at')->nullable()->after('privacy_consent_version');
            $table->boolean('analytics_opt_in')->default(false)->after('privacy_consent_accepted_at');
        });

        Schema::create('user_reminder_settings', function (Blueprint $table): void {
            $table->id();
            $table->foreignId('user_id')->unique()->constrained()->cascadeOnDelete();
            $table->boolean('daily_checkin_enabled')->default(true);
            $table->string('daily_checkin_time', 5)->default('21:00');
            $table->boolean('water_reminder_enabled')->default(false);
            $table->string('water_reminder_time', 5)->default('20:30');
            $table->boolean('sleep_reminder_enabled')->default(false);
            $table->string('sleep_reminder_time', 5)->default('22:30');
            $table->boolean('goal_progress_enabled')->default(true);
            $table->string('goal_progress_time', 5)->default('09:00');
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('user_reminder_settings');

        Schema::table('users', function (Blueprint $table): void {
            $table->dropColumn([
                'locale',
                'privacy_consent_version',
                'privacy_consent_accepted_at',
                'analytics_opt_in',
            ]);
        });
    }
};
