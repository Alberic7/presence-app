<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Filiere extends Model
{
    protected $table = 'filieres';

    protected $fillable = ['nom'];

    public function cours() { return $this->hasMany(Cours::class); }
}
