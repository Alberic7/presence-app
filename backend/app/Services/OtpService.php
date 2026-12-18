<?php

namespace App\Services;

use App\Models\OtpCode;
use App\Models\User;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Mail;
use Throwable;

class OtpService
{
    /** Retourne false si un code a été envoyé il y a moins d'une minute : il reste valable. */
    public function envoyer(User $user): bool
    {
        $ancien = OtpCode::where('user_id', $user->id)->first();

        if ($ancien && ! $ancien->verifie_a && $ancien->updated_at->gt(now()->subMinute())) {
            return false;
        }

        $code = str_pad((string) random_int(0, 999999), 6, '0', STR_PAD_LEFT);

        $otp = OtpCode::updateOrCreate(['user_id' => $user->id], [
            'code_hash' => Hash::make($code),
            'essais' => 0,
            'expire_a' => now()->addMinutes(5),
            'verifie_a' => null,
        ]);

        try {
            Mail::raw("Votre code de connexion : $code (valable 5 minutes).",
                fn ($m) => $m->to($user->email)->subject('Code de connexion'));
        } catch (Throwable $e) {
            $otp->delete();
            throw $e;
        }

        return true;
    }

    public function verifier(User $user, string $code): bool
    {
        return DB::transaction(function () use ($user, $code) {
            $otp = OtpCode::where('user_id', $user->id)->lockForUpdate()->first();

            if (! $otp || $otp->verifie_a || $otp->essais >= 5 || $otp->expire_a->isPast()) {
                return false;
            }

            if (! Hash::check($code, $otp->code_hash)) {
                // "essais" seul : updated_at sert à limiter les renvois.
                OtpCode::withoutTimestamps(fn () => $otp->increment('essais'));

                return false;
            }

            $otp->update(['verifie_a' => now()]);

            return true;
        });
    }
}
