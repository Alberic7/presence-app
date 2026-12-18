<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Creneau extends Model
{
    protected $table = 'creneaux';

    protected $fillable = ['cours_id', 'salle_id', 'jour', 'heure_debut', 'heure_fin'];

    protected $casts = ['jour' => 'integer'];

    public function cours() { return $this->belongsTo(Cours::class); }

    public function salle() { return $this->belongsTo(Salle::class); }
}
