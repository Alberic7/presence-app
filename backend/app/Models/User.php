<?php

namespace App\Models;

// use Illuminate\Contracts\Auth\MustVerifyEmail;
use Database\Factories\UserFactory;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Attributes\Hidden;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Notifications\Notifiable;
use Laravel\Sanctum\HasApiTokens;

#[Fillable(['name', 'email', 'password'])]
#[Hidden(['password', 'remember_token'])]
class User extends Authenticatable
{
    /** @use HasFactory<UserFactory> */
    use HasApiTokens, HasFactory, Notifiable;

    /**
     * Get the attributes that should be cast.
     *
     * @return array<string, string>
     */
    protected function casts(): array
    {
        return [
            'email_verified_at' => 'datetime',
            'password' => 'hashed',
        ];
    }

    // "role" n'est volontairement pas dans Fillable : il se définit explicitement côté serveur.

    /** Cours auxquels l'étudiant est inscrit. */
    public function coursSuivis()
    {
        return $this->belongsToMany(Cours::class, 'inscriptions', 'etudiant_id', 'cours_id')->withTimestamps();
    }

    /** Cours donnés par l'enseignant. */
    public function coursEnseignes()
    {
        return $this->hasMany(Cours::class, 'enseignant_id');
    }
}
