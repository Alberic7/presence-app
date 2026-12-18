<?php

return [

    /*
    | Zone de pointage : position de l'ENEAM (Cotonou), relevée sur Google Maps. Elle sert à toutes
    | les séances, et aux salles dont les coordonnées ne sont pas précisées.
    | Les coins du campus sont à 94 m au plus : 120 m laisse une marge pour l'imprécision du GPS.
    */
    'latitude' => (float) env('PRESENCE_LATITUDE', 6.3643047),
    'longitude' => (float) env('PRESENCE_LONGITUDE', 2.4085315),
    'rayon' => (int) env('PRESENCE_RAYON', 120), // en mètres

];
