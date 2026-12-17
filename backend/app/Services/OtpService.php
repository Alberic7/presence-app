<?php

namespace App\Services;

use App\Models\User;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Facades\Mail;
use Throwable;

class OtpService
{
    private const DUREE_MINUTES = 5;
    private const ESSAIS_MAX = 5;
    private const DELAI_RENVOI_SECONDES = 60;

    /** Envoie un code par e-mail. Retourne false si un code vient d'être envoyé. */
    public function envoyer(User $user, int $seanceId): bool
    {
        $cle = $this->cle($user->id, $seanceId);

        if (! Cache::add("$cle:renvoi", true, self::DELAI_RENVOI_SECONDES)) {
            return false;
        }

        $code = str_pad((string) random_int(0, 999999), 6, '0', STR_PAD_LEFT);
        $expire = now()->addMinutes(self::DUREE_MINUTES);

        Cache::put($cle, ['hash' => Hash::make($code), 'essais' => 0, 'expire' => $expire], $expire);

        try {
            Mail::raw(
                "Votre code de présence : $code (valable " . self::DUREE_MINUTES . ' minutes).',
                fn ($message) => $message->to($user->email)->subject('Code de présence')
            );
        } catch (Throwable $e) {
            Cache::forget($cle);
            Cache::forget("$cle:renvoi");
            Log::error('otp.envoi_echoue', ['user_id' => $user->id, 'seance_id' => $seanceId, 'erreur' => $e->getMessage()]);
            throw $e;
        }

        return true;
    }

    /** Code à usage unique, limité à ESSAIS_MAX tentatives. */
    public function verifier(User $user, int $seanceId, string $code): bool
    {
        $cle = $this->cle($user->id, $seanceId);

        // Verrou : empêche deux vérifications simultanées de contourner la limite.
        return Cache::lock("$cle:verrou", 5)->block(3, function () use ($cle, $code, $user, $seanceId) {
            $otp = Cache::get($cle);

            if (! $otp || $otp['essais'] >= self::ESSAIS_MAX) {
                return false;
            }

            if (! Hash::check($code, $otp['hash'])) {
                $otp['essais']++;
                Cache::put($cle, $otp, $otp['expire']);
                Log::warning('otp.code_invalide', ['user_id' => $user->id, 'seance_id' => $seanceId, 'essais' => $otp['essais']]);

                return false;
            }

            Cache::forget($cle);

            return true;
        });
    }

    private function cle(int $userId, int $seanceId): string
    {
        return "otp:$userId:$seanceId";
    }
}