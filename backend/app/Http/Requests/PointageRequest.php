<?php

namespace App\Http\Requests;

use App\Models\AuditLog;
use Illuminate\Foundation\Http\FormRequest;

class PointageRequest extends FormRequest
{
    // L'étudiant doit être inscrit au cours de la séance.
    public function authorize(): bool
    {
        return $this->route('seance')->cours->etudiants()->whereKey($this->user()->id)->exists();
    }

    protected function failedAuthorization(): void
    {
        AuditLog::refuserPointage($this->user()->id, $this->route('seance'), 'inscription');

        parent::failedAuthorization();
    }

    public function rules(): array
    {
        return [
            'qr' => 'required|string|max:200',
            'latitude' => 'required|numeric|between:-90,90',
            'longitude' => 'required|numeric|between:-180,180',
            'precision' => 'required|numeric|min:0',
        ];
    }
}
