<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Requests\PointageRequest;
use App\Models\Seance;
use App\Services\PointageService;

class PointageController extends Controller
{
    public function store(PointageRequest $request, Seance $seance, PointageService $service)
    {
        return $service->pointer($request->user(), $seance, $request->validated());
    }
}