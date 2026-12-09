<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('drink_catalog_items', function (Blueprint $table): void {
            $table->uuid('id')->primary();
            $table->foreignId('user_id')->nullable()->constrained()->cascadeOnDelete();
            $table->string('name', 120);
            $table->string('brand', 100)->nullable();
            $table->string('category', 30)->default('other');
            $table->unsignedSmallInteger('default_volume_ml');
            $table->string('default_unit_label', 20)->default('serving');
            $table->decimal('abv_percent', 5, 2);
            $table->string('barcode', 64)->nullable();
            $table->json('serving_presets_json')->nullable();
            $table->timestamps();
            $table->softDeletes();

            $table->index(['category', 'name']);
            $table->index(['user_id', 'category']);
            $table->index('barcode');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('drink_catalog_items');
    }
};
