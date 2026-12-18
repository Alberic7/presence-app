<?php

return [

    /*
    | Position de l'ENEAM (Cotonou), relevée sur Google Maps. Elle sert pour toutes les salles
    | dont les coordonnées ne sont pas précisées.
    */
    'latitude' => (float) env('PRESENCE_LATITUDE', 6.3643047),
    'longitude' => (float) env('PRESENCE_LONGITUDE', 2.4085315),
    'rayon' => (int) env('PRESENCE_RAYON', 50), // en mètres

];
