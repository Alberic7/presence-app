<?php

namespace App\Http\Middleware;

use App\Models\Appareil;
use App\Models\AuditLog;
use Closure;
use Illuminate\Http\Request;

class EnsureDeviceRegistered
{
    public function handle(Request $request, Closure $next)
    {
        $ok = Appareil::where('user_id', $request->user()->id)
            ->where('identifiant', (string) $request->header('X-Appareil-Id'))
            ->exists();

        if (! $ok) {
            AuditLog::refuserPointage($request->user()->id, $request->route('seance'), 'appareil');
            abort(403, 'Appareil non reconnu.');
        }

        return $next($request);
    }
}