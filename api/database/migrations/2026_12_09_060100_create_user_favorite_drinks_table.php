<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('user_favorite_drinks', function (Blueprint $table): void {
            $table->id();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            $table->uuid('drink_catalog_item_id');
            $table->timestamps();

            $table->foreign('drink_catalog_item_id')
                ->references('id')
                ->on('drink_catalog_items')
                ->cascadeOnDelete();

            $table->unique(['user_id', 'drink_catalog_item_id'], 'uq_user_favorite_drink');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('user_favorite_drinks');
    }
};
