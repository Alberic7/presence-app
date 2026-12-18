<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Middleware\EnsureOtpVerified;
use App\Models\User;
use App\Services\OtpService;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\RateLimiter;
use Illuminate\Support\Str;

class AuthController extends Controller
{
    private const ECHECS_MAX = 5;

    private const VERROUILLAGE_SECONDES = 900;

    public function login(Request $request, OtpService $otp)
    {
        $data = $request->validate([
            'email' => 'required|email',
            'password' => 'required|string',
        ]);

        // Verrouillage du couple compte + IP après plusieurs échecs.
        $cle = 'login:'.Str::lower($data['email']).'|'.$request->ip();
        abort_if(
            RateLimiter::tooManyAttempts($cle, self::ECHECS_MAX),
            429,
            'Trop de tentatives. Réessayez plus tard.'
        );

        $user = User::where('email', $data['email'])->first();

        if (! $user || ! Hash::check($data['password'], $user->password)) {
            RateLimiter::hit($cle, self::VERROUILLAGE_SECONDES);
            abort(401, 'Identifiants incorrects.');
        }

        RateLimiter::clear($cle);

        // Étudiant : jeton provisoire, à compléter avec le code envoyé par e-mail.
        $otpRequis = $user->role === 'etudiant';
        if ($otpRequis) {
            $otp->envoyer($user);
        }

        return response()->json([
            'token' => $user->createToken('mobile', $otpRequis ? [EnsureOtpVerified::PROVISOIRE] : ['*'])->plainTextToken,
            'otp_requis' => $otpRequis,
            'user' => $user,
        ]);
    }

    public function logout(Request $request)
    {
        $request->user()->currentAccessToken()->delete();

        return response()->noContent();
    }

    public function me(Request $request)
    {
        return $request->user();
    }
}
