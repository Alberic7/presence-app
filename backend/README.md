# API de gestion des présences

Serveur Laravel 13 de la plateforme. L'installation est décrite dans le [README principal](../README.md) et les routes dans la
[documentation de l'API](../docs/api.md).

## Repères

- `routes/api.php` : connexion, gestion, import, export et tableaux de bord. `routes/pointage.php` : séances, QR, pointage,
  présences et téléphones.
- `app/Services/PointageService.php` : règles d'acceptation d'un pointage.
- `app/Services/QrService.php` : code QR signé, renouvelé toutes les 2 minutes.
- `config/presence.php` : zone de pointage, 120 m autour de l'ENEAM.
- `database/seeders/DemoSeeder.php` : comptes et cours de démonstration.

```bash
php artisan test
```
