<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Appareil;
use App\Models\User;
use Illuminate\Http\Request;

class AppareilController extends Controller
{
    public function store(Request $request)
    {
        $data = $request->validate(['identifiant' => 'required|string|max:100']);
        $userId = $request->user()->id;

        $appareil = Appareil::where('user_id', $userId)->first();

        if (! $appareil) {
            abort_if(Appareil::where($data)->exists(), 403, 'Appareil déjà lié à un autre compte.');
            $appareil = Appareil::create($data + ['user_id' => $userId]);
        }

        abort_unless($appareil->identifiant === $data['identifiant'], 403, "Changement d'appareil : voir l'administrateur.");

        return $appareil;
    }

    public function destroy(User $user)
    {
        Appareil::where('user_id', $user->id)->delete();

        return response()->noContent();
    }
}