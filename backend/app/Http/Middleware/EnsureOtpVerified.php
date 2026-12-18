<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;

/** Refuse le jeton provisoire remis à l'étudiant tant qu'il n'a pas saisi le code reçu par e-mail. */
class EnsureOtpVerified
{
    /** Seul droit du jeton provisoire. Un jeton complet a tous les droits (*). */
    public const PROVISOIRE = 'otp';

    public function handle(Request $request, Closure $next)
    {
        abort_unless($request->user()->tokenCan('complet'), 403, "Validez d'abord votre code.");

        return $next($request);
    }
}
