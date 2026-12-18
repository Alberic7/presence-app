<?php

namespace App\Services;

use App\Models\Seance;

/**
 * QR code affiché par l'enseignant. Il est signé par le serveur et change toutes les 2 minutes ;
 * rien n'est enregistré en base.
 */
class QrService
{
    public const DUREE = 120;

    /** Après un changement, l'ancien QR reste accepté le temps de vérifier position et empreinte. */
    public const TOLERANCE = 30;

    /** @return array{contenu: string, expire_dans: int} */
    public function generer(Seance $seance): array
    {
        $maintenant = now()->getTimestamp();

        return [
            'contenu' => $this->contenu($seance, intdiv($maintenant, self::DUREE)),
            'expire_dans' => self::DUREE - $maintenant % self::DUREE,
        ];
    }

    public function estValide(Seance $seance, string $contenu): bool
    {
        $maintenant = now()->getTimestamp();
        $periode = intdiv($maintenant, self::DUREE);

        if (hash_equals($this->contenu($seance, $periode), $contenu)) {
            return true;
        }

        return $maintenant % self::DUREE < self::TOLERANCE
            && hash_equals($this->contenu($seance, $periode - 1), $contenu);
    }

    private function contenu(Seance $seance, int $periode): string
    {
        $signature = hash_hmac('sha256', "qr-presence|{$seance->id}|$periode", config('app.key'));

        return "PRESENCE:{$seance->id}:$signature";
    }
}
