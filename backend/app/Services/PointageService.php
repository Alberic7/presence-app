<?php

namespace App\Services;

use App\Models\AuditLog;
use App\Models\Presence;
use App\Models\Seance;
use App\Models\User;
use Illuminate\Support\Arr;

class PointageService
{
    public function __construct(private GeoService $geo, private QrService $qr) {}

    public function pointer(User $user, Seance $seance, array $data): Presence
    {
        abort_unless($seance->estEnCours(), 409, "La séance n'est pas ouverte.");

        if (! $this->qr->estValide($seance, $data['qr'])) {
            $this->refuser($user, $seance, 'qr', 'QR code invalide ou expiré. Scannez celui affiché maintenant.');
        }

        if (! $this->geo->estDansLeRayon(
            $data['latitude'], $data['longitude'], $data['precision'],
            $seance->latitude, $seance->longitude, $seance->rayon
        )) {
            $this->refuser($user, $seance, 'position', "Position hors de l'établissement ou trop imprécise.");
        }

        $presence = Presence::firstOrCreate(
            ['seance_id' => $seance->id, 'etudiant_id' => $user->id],
            Arr::only($data, ['latitude', 'longitude', 'precision']) + ['pointee_a' => now()]
        );
        abort_unless($presence->wasRecentlyCreated, 409, 'Présence déjà enregistrée.');

        $this->journal($user, 'pointage.accepte', ['seance_id' => $seance->id]);

        return $presence;
    }

    private function refuser(User $user, Seance $seance, string $motif, string $message): never
    {
        $this->journal($user, 'pointage.refuse', ['seance_id' => $seance->id, 'motif' => $motif]);
        abort(422, $message);
    }

    private function journal(User $user, string $action, array $details): void
    {
        AuditLog::create(['user_id' => $user->id, 'action' => $action, 'details' => $details, 'ip' => request()->ip()]);
    }
}
