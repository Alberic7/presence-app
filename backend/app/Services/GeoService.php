<?php

namespace App\Services;

class GeoService
{
    private const RAYON_TERRE_M = 6371000;

    /** Distance en mètres entre deux points (formule de Haversine). */
    public function distanceMetres(float $lat1, float $lng1, float $lat2, float $lng2): float
    {
        $dLat = deg2rad($lat2 - $lat1);
        $dLng = deg2rad($lng2 - $lng1);

        $a = sin($dLat / 2) ** 2
            + cos(deg2rad($lat1)) * cos(deg2rad($lat2)) * sin($dLng / 2) ** 2;

        return 2 * self::RAYON_TERRE_M * asin(min(1.0, sqrt($a)));
    }

    /** Refuse aussi les positions GPS trop imprécises. */
    public function estDansLeRayon(
        float $lat,
        float $lng,
        float $precision,
        float $salleLat,
        float $salleLng,
        float $rayon,
        float $precisionMax = 50
    ): bool {
        if ($precision < 0 || $precision > $precisionMax) {
            return false;
        }

        return $this->distanceMetres($lat, $lng, $salleLat, $salleLng) <= $rayon;
    }
}