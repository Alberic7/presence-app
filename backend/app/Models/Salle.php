<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Salle extends Model
{
    protected $table = 'salles';

    protected $fillable = ['nom', 'latitude', 'longitude', 'rayon'];

    protected $casts = ['latitude' => 'float', 'longitude' => 'float', 'rayon' => 'integer'];

    public function creneaux() { return $this->hasMany(Creneau::class); }
}
