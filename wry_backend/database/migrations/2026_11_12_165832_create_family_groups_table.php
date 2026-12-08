<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('family_groups', function (Blueprint $table) {
            $table->id();
            $table->string('group_name');
            $table->foreignId('patient_id')->constrained('users')->onDelete('cascade');
            $table->string('invite_code', 8)->unique();
            $table->string('patient_phone')->nullable();
            $table->string('medical_notes')->nullable();
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('family_groups');
    }
};
