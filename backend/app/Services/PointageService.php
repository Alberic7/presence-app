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
        if (! $seance->estEnCours()) {
            $this->refuser($user, $seance, 'seance', "La séance n'est pas ouverte.", 409);
        }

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

        if (! $presence->wasRecentlyCreated) {
            $this->refuser($user, $seance, 'doublon', 'Présence déjà enregistrée.', 409);
        }

        AuditLog::accepterPointage($user->id, $seance);

        return $presence;
    }

    private function refuser(User $user, Seance $seance, string $motif, string $message, int $statut = 422): never
    {
        AuditLog::refuserPointage($user->id, $seance, $motif);
        abort($statut, $message);
    }
}
