<?php

namespace App\Http\Middleware;

use App\Models\OtpCode;
use Closure;
use Illuminate\Http\Request;

class EnsureOtpVerified
{
    public function handle(Request $request, Closure $next)
    {
        $ok = OtpCode::where('user_id', $request->user()->id)
            ->where('seance_id', $request->route('seance')->id)
            ->where('verifie_a', '>=', now()->subMinutes(5))
            ->exists();

        abort_unless($ok, 403, "Validez d'abord votre code.");
        return $next($request);
    }
}