<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\RateLimiter;
use Illuminate\Support\Str;

class AuthController extends Controller
{
    private const ECHECS_MAX = 5;

    private const VERROUILLAGE_SECONDES = 900;

    public function login(Request $request)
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

        return response()->json([
            'token' => $user->createToken('mobile')->plainTextToken,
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
