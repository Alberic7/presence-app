<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class OtpCode extends Model
{
    protected $fillable = ['user_id', 'seance_id', 'code_hash', 'essais', 'expire_a', 'verifie_a'];

    protected $casts = ['expire_a' => 'datetime', 'verifie_a' => 'datetime'];
}