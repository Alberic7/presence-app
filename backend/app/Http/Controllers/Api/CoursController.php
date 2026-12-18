<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Cours;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;

class CoursController extends Controller
{
    private const RELATIONS = ['filiere', 'enseignant:id,name,email', 'creneaux.salle'];

    /** L'administrateur voit tous les cours, l'enseignant uniquement les siens. */
    public function index(Request $request)
    {
        $user = $request->user();

        return Cours::with(self::RELATIONS)
            ->withCount('etudiants')
            ->when($user->role !== 'admin', fn ($q) => $q->where('enseignant_id', $user->id))
            ->orderBy('code')
            ->get();
    }

    public function store(Request $request)
    {
        $cours = Cours::create($this->valider($request));

        return response()->json($this->detail($cours), 201);
    }

    public function show(Request $request, Cours $cours)
    {
        $user = $request->user();
        abort_unless($user->role === 'admin' || $cours->enseignant_id === $user->id, 403);

        return $this->detail($cours);
    }

    public function update(Request $request, Cours $cours)
    {
        $cours->update($this->valider($request, $cours));

        return $this->detail($cours);
    }

    public function destroy(Cours $cours)
    {
        // Les séances portent les présences : on ne les perd pas en supprimant un cours.
        abort_if($cours->seances()->exists(), 409, 'Ce cours a déjà des séances.');
        $cours->delete();

        return response()->noContent();
    }

    private function detail(Cours $cours): Cours
    {
        return $cours->load([...self::RELATIONS, 'etudiants:id,name,email'])->loadCount('etudiants');
    }

    private function valider(Request $request, ?Cours $cours = null): array
    {
        $requis = $cours ? 'sometimes' : 'required';

        return $request->validate([
            'code' => [$requis, 'string', 'max:30', Rule::unique('cours')->ignore($cours)],
            'intitule' => [$requis, 'string', 'max:255'],
            'filiere_id' => [$requis, 'integer', Rule::exists('filieres', 'id')],
            'enseignant_id' => [$requis, 'integer', Rule::exists('users', 'id')->where('role', 'enseignant')],
        ]);
    }
}
