<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class AuditLog extends Model
{
    protected $fillable = ['user_id', 'action', 'details', 'ip'];

    protected $casts = ['details' => 'array'];

    /** Motifs de refus : appareil, inscription, seance, qr, position, doublon. */
    public static function refuserPointage(int $userId, Seance $seance, string $motif): void
    {
        self::pointage($userId, 'pointage.refuse', ['seance_id' => $seance->id, 'motif' => $motif]);
    }

    public static function accepterPointage(int $userId, Seance $seance): void
    {
        self::pointage($userId, 'pointage.accepte', ['seance_id' => $seance->id]);
    }

    private static function pointage(int $userId, string $action, array $details): void
    {
        self::create(['user_id' => $userId, 'action' => $action, 'details' => $details, 'ip' => request()->ip()]);
    }
}