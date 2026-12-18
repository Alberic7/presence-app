<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('filieres', function (Blueprint $table) {
            $table->id();
            $table->string('nom')->unique();
            $table->timestamps();
        });

        Schema::create('salles', function (Blueprint $table) {
            $table->id();
            $table->string('nom')->unique();
            $table->decimal('latitude', 10, 7);
            $table->decimal('longitude', 10, 7);
            $table->unsignedSmallInteger('rayon')->default(50); // en mètres
            $table->timestamps();
        });

        Schema::create('cours', function (Blueprint $table) {
            $table->id();
            $table->string('code', 30)->unique();
            $table->string('intitule');
            $table->foreignId('filiere_id')->constrained('filieres')->restrictOnDelete();
            $table->foreignId('enseignant_id')->constrained('users')->restrictOnDelete();
            $table->timestamps();
        });

        Schema::create('creneaux', function (Blueprint $table) {
            $table->id();
            $table->foreignId('cours_id')->constrained('cours')->cascadeOnDelete();
            $table->foreignId('salle_id')->constrained('salles')->restrictOnDelete();
            $table->unsignedTinyInteger('jour'); // 1 = lundi ... 7 = dimanche
            $table->time('heure_debut');
            $table->time('heure_fin');
            $table->timestamps();
            $table->unique(['cours_id', 'jour', 'heure_debut']);
        });

        Schema::create('inscriptions', function (Blueprint $table) {
            $table->id();
            $table->foreignId('cours_id')->constrained('cours')->cascadeOnDelete();
            $table->foreignId('etudiant_id')->constrained('users')->cascadeOnDelete();
            $table->timestamps();
            $table->unique(['cours_id', 'etudiant_id']);
        });
    }

    public function down(): void
    {
        foreach (['inscriptions', 'creneaux', 'cours', 'salles', 'filieres'] as $table) {
            Schema::dropIfExists($table);
        }
    }
};
