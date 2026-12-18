<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Cours extends Model
{
    protected $table = 'cours';

    protected $fillable = ['code', 'intitule', 'filiere_id', 'enseignant_id'];

    public function filiere() { return $this->belongsTo(Filiere::class); }

    public function enseignant() { return $this->belongsTo(User::class, 'enseignant_id'); }

    public function creneaux() { return $this->hasMany(Creneau::class); }

    public function seances() { return $this->hasMany(Seance::class); }

    public function etudiants()
    {
        return $this->belongsToMany(User::class, 'inscriptions', 'cours_id', 'etudiant_id')->withTimestamps();
    }
}
