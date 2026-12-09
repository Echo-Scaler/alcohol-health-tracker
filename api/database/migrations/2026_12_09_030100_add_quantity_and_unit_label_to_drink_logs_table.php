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
            $table->unsignedSmallInteger('quantity')->default(1)->after('volume_ml');
            $table->string('unit_label', 24)->default('serving')->after('quantity');
        });
    }

    public function down(): void
    {
        Schema::table('drink_logs', function (Blueprint $table): void {
            $table->dropColumn(['quantity', 'unit_label']);
        });
    }
};
