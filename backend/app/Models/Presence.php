<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Presence extends Model
{
    protected $fillable = ['seance_id', 'etudiant_id', 'pointee_a', 'latitude', 'longitude', 'precision'];

    protected $casts = ['pointee_a' => 'datetime'];

    public function seance() { return $this->belongsTo(Seance::class); }
}

