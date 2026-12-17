<?php

namespace App\Services;

use App\Models\AuditLog;
use App\Models\OtpCode;
use App\Models\Presence;
use App\Models\Seance;
use App\Models\User;

class PointageService
{
    public function __construct(private GeoService $geo) {}

    public function pointer(User $user, Seance $seance, array $data): Presence
    {
        abort_unless($seance->ouverte_a && ! $seance->fermee_a, 409, "La séance n'est pas ouverte.");

        if (! $this->geo->estDansLeRayon(
            $data['latitude'], $data['longitude'], $data['precision'],
            $seance->latitude, $seance->longitude, $seance->rayon
        )) {
            $this->journal($user, 'pointage.refuse', ['seance_id' => $seance->id, 'motif' => 'position']);
            abort(422, 'Position hors de la salle ou trop imprécise.');
        }

        $presence = Presence::firstOrCreate(
            ['seance_id' => $seance->id, 'etudiant_id' => $user->id],
            $data + ['pointee_a' => now()]
        );

        // Le code vérifié ne sert qu'une fois.
        OtpCode::where(['user_id' => $user->id, 'seance_id' => $seance->id])->delete();
        $this->journal($user, 'pointage.accepte', ['seance_id' => $seance->id]);

        return $presence;
    }

    private function journal(User $user, string $action, array $details): void
    {
        AuditLog::create(['user_id' => $user->id, 'action' => $action, 'details' => $details, 'ip' => request()->ip()]);
    }
}