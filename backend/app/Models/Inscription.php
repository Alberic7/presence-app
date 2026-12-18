<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Inscription extends Model
{
    protected $table = 'inscriptions';

    protected $fillable = ['cours_id', 'etudiant_id'];

    public function cours() { return $this->belongsTo(Cours::class); }

    public function etudiant() { return $this->belongsTo(User::class, 'etudiant_id'); }
}
