<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Salle;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;

class SalleController extends Controller
{
    public function index()
    {
        return Salle::orderBy('nom')->get();
    }

    public function store(Request $request)
    {
        // Sans coordonnées, la salle prend la position et le rayon de l'ENEAM.
        $salle = Salle::create($this->valider($request) + config('presence'));

        return response()->json($salle, 201);
    }

    public function show(Salle $salle)
    {
        return $salle;
    }

    public function update(Request $request, Salle $salle)
    {
        $salle->update($this->valider($request, $salle));

        return $salle;
    }

    public function destroy(Salle $salle)
    {
        abort_if($salle->creneaux()->exists(), 409, "Salle utilisée dans l'emploi du temps.");
        $salle->delete();

        return response()->noContent();
    }

    private function valider(Request $request, ?Salle $salle = null): array
    {
        // En modification, seuls les champs envoyés sont vérifiés.
        $requis = $salle ? 'sometimes' : 'required';

        return $request->validate([
            'nom' => [$requis, 'string', 'max:255', Rule::unique('salles')->ignore($salle)],
            'latitude' => ['required_with:longitude', 'numeric', 'between:-90,90'],
            'longitude' => ['required_with:latitude', 'numeric', 'between:-180,180'],
            'rayon' => ['sometimes', 'integer', 'between:10,200'],
        ]);
    }
}
