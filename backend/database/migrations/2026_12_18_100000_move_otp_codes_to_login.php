<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/** Le code par e-mail sert à la connexion, plus au pointage. Les anciens codes, valables 5 minutes, sont perdus. */
return new class extends Migration
{
    public function up(): void
    {
        $this->recreer(parSeance: false);
    }

    public function down(): void
    {
        $this->recreer(parSeance: true);
    }

    private function recreer(bool $parSeance): void
    {
        Schema::dropIfExists('otp_codes');
        Schema::create('otp_codes', function (Blueprint $table) use ($parSeance) {
            $table->id();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            if ($parSeance) {
                $table->foreignId('seance_id')->constrained()->cascadeOnDelete();
            }
            $table->string('code_hash');
            $table->unsignedTinyInteger('essais')->default(0);
            $table->dateTime('expire_a');
            $table->dateTime('verifie_a')->nullable();
            $table->timestamps();
            $table->unique($parSeance ? ['user_id', 'seance_id'] : ['user_id']);
        });
    }
};
