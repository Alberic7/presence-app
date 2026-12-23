<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;

class Seance extends Model
{
    protected $fillable = ['cours_id', 'debut', 'fin', 'latitude', 'longitude', 'rayon', 'ouverte_a', 'fermee_a'];

    protected $casts = ['debut' => 'datetime', 'fin' => 'datetime', 'ouverte_a' => 'datetime', 'fermee_a' => 'datetime'];

    /** Ouverte par l'enseignant, pas encore fermée, et heure de fin non dépassée. */
    public function estEnCours(): bool
    {
        return $this->ouverte_a && ! $this->fermee_a && $this->fin->isFuture();
    }

    /** Ouvertes par l'enseignant, puis fermées ou arrivées à leur heure de fin. */
    public function scopeTerminees(Builder $query): void
    {
        $query->whereNotNull('ouverte_a')
            ->where(fn ($q) => $q->whereNotNull('fermee_a')->orWhere('fin', '<', now()));
    }

    public function cours() { return $this->belongsTo(Cours::class); }

    public function presences() { return $this->hasMany(Presence::class); }
}