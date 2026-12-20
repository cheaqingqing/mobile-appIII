
<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('properties', function (Blueprint $table) {
            $table->id();

            $table->foreignId('owner_id')
                ->constrained('users')
                ->cascadeOnDelete();

            $table->string('title');
            $table->string('type', 20); // house or room

            $table->text('description')->nullable();

            $table->decimal('price', 12, 2);
            $table->string('currency', 3)->default('KHR');

            $table->string('address');

            // Google Maps coordinates
            $table->decimal('latitude', 10, 7)->nullable();
            $table->decimal('longitude', 10, 7)->nullable();

            // available or rented
            $table->string('status', 20)->default('available');

            $table->timestamps();

            $table->index(['status', 'type']);
            $table->index('owner_id');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('properties');
    }
};
