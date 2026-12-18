<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Presence;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Arr;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\Rule;

class EtudiantController extends Controller
{
    public function index()
    {
        return User::where('role', 'etudiant')
            ->with('coursSuivis:id,code,intitule')
            ->orderBy('name')
            ->get();
    }

    public function store(Request $request)
    {
        $data = $this->valider($request);

        $etudiant = DB::transaction(function () use ($data) {
            $etudiant = new User(Arr::except($data, 'cours_ids'));
            $etudiant->role = 'etudiant'; // jamais lu depuis la requête
            $etudiant->save();
            $etudiant->coursSuivis()->sync($data['cours_ids'] ?? []);

            return $etudiant;
        });

        return response()->json($this->detail($etudiant), 201);
    }

    public function show(User $etudiant)
    {
        $this->verifierEtudiant($etudiant);

        return $this->detail($etudiant);
    }

    public function update(Request $request, User $etudiant)
    {
        $this->verifierEtudiant($etudiant);
        $data = $this->valider($request, $etudiant);

        DB::transaction(function () use ($data, $etudiant) {
            $etudiant->update(Arr::except($data, 'cours_ids'));

            // La liste envoyée remplace les inscriptions ; absente, elles ne changent pas.
            if (array_key_exists('cours_ids', $data)) {
                $etudiant->coursSuivis()->sync($data['cours_ids']);
            }

            // Nouveau mot de passe : les anciennes connexions sont fermées.
            if (isset($data['password'])) {
                $etudiant->tokens()->delete();
            }
        });

        return $this->detail($etudiant);
    }

    public function destroy(User $etudiant)
    {
        $this->verifierEtudiant($etudiant);
        abort_if(Presence::where('etudiant_id', $etudiant->id)->exists(), 409, 'Cet étudiant a déjà des présences.');

        DB::transaction(function () use ($etudiant) {
            $etudiant->tokens()->delete();
            $etudiant->delete();
        });

        return response()->noContent();
    }

    /** Empêche de modifier un enseignant ou un administrateur par ces routes. */
    private function verifierEtudiant(User $user): void
    {
        abort_unless($user->role === 'etudiant', 404);
    }

    private function detail(User $etudiant): User
    {
        return $etudiant->load('coursSuivis:id,code,intitule');
    }

    private function valider(Request $request, ?User $etudiant = null): array
    {
        $requis = $etudiant ? 'sometimes' : 'required';

        return $request->validate([
            'name' => [$requis, 'string', 'max:255'],
            'email' => [$requis, 'email', 'max:255', Rule::unique('users')->ignore($etudiant)],
            'password' => [$requis, 'string', 'min:8', 'max:72'],
            'cours_ids' => ['sometimes', 'array'],
            'cours_ids.*' => ['integer', 'distinct', Rule::exists('cours', 'id')],
        ]);
    }
}
