# Plateforme de gestion des présences aux cours

Projet du Groupe 10, ENEAM (Université d'Abomey-Calavi), année 2026-2027.

L'enseignant ouvre une séance et affiche un code QR. L'étudiant le scanne avec l'application mobile, et le serveur
vérifie qu'il est bien à l'ENEAM, avec son propre téléphone, avant d'enregistrer sa présence.

## Fonctionnalités

| Rôle | Ce qu'il peut faire |
|---|---|
| Étudiant | se connecter avec un mot de passe puis un code reçu par e-mail, pointer, voir son historique et son assiduité |
| Enseignant | créer, ouvrir et clôturer une séance, afficher le QR, suivre les présences en direct, les exporter en PDF ou CSV |
| Administrateur | gérer les cours, les salles et les étudiants, importer l'emploi du temps, détacher un téléphone, exporter les présences |

Chaque rôle a aussi son tableau de bord.

## Sécurité du pointage

Le serveur accepte un pointage seulement si :

- l'étudiant a validé le code reçu par e-mail et il est inscrit au cours ;
- la séance est ouverte et son heure de fin n'est pas dépassée ;
- le code QR est signé par le serveur, propre à la séance et récent (il change toutes les 2 minutes) ;
- la position est à 120 m au plus de l'ENEAM, avec une précision de 50 m au plus ;
- le téléphone est celui enregistré pour le compte ;
- l'étudiant n'a pas déjà pointé pour cette séance.

Avant l'envoi, le téléphone demande l'empreinte, le visage ou le code de déverrouillage. Les pointages
acceptés et les refus sont inscrits dans un journal. Les limites connues sont décrites dans le rapport, section 6.

## Organisation du dépôt

| Dossier | Contenu |
|---|---|
| [`backend/`](backend) | API Laravel 13, Sanctum, MySQL |
| [`mobile/`](mobile) | application Flutter des trois rôles |
| [`docs/`](docs) | documents et diagrammes |

## Documents

- [Rapport du projet](docs/Rapport_projet_gestion_presences.pdf)
- [Document de cadrage](docs/document-de-cadrage.pdf)
- [Documentation de l'API](docs/api.md)
- Diagrammes : [cas d'utilisation](docs/cas-utilisation.png), [séquence du pointage](docs/sequence-pointage.png),
  [classes](docs/classes.png), [MCD](docs/mcd.png)

## Installation

### Serveur

Il faut PHP 8.4.1 ou plus avec les extensions `gd` et `zip`, Composer, et MySQL avec une base vide nommée `presence_app`.

```bash
cd backend
composer install
cp .env.example .env
php artisan key:generate
```

Dans `backend/.env`, indiquer la base MySQL :

```ini
DB_CONNECTION=mysql
DB_HOST=127.0.0.1
DB_PORT=3306
DB_DATABASE=presence_app
DB_USERNAME=root
DB_PASSWORD=
```

Puis créer les tables et les données de démonstration, et lancer le serveur :

```bash
php artisan migrate --seed
php artisan serve --host=0.0.0.0
```

Par défaut, aucun e-mail ne part : le code de connexion s'écrit dans `backend/storage/logs/laravel.log`. L'envoi réel par
Gmail se règle dans `.env`.

### Application mobile

Il faut Flutter 3.50 ou plus.

```bash
cd mobile
flutter pub get
flutter run                                                          # émulateur Android
flutter run --dart-define=API_BASE_URL=http://IP_DU_PC:8000/api      # vrai téléphone, sur le même réseau
```

### Comptes de démonstration

| Rôle | Adresse |
|---|---|
| Administrateur | `admin@example.com` |
| Enseignants | `enseignant1@example.com`, `enseignant2@example.com` |
| Étudiants | `etudiant1@example.com` à `etudiant10@example.com` |

Le mot de passe commun est dans [`DemoSeeder.php`](backend/database/seeders/DemoSeeder.php). Ces comptes servent seulement aux
essais. Hors de l'ENEAM, changer `PRESENCE_LATITUDE` et `PRESENCE_LONGITUDE` dans `backend/.env` avant d'ouvrir une séance.

## Tests

```bash
cd backend && php artisan test
cd mobile && flutter test
```

Le 23 décembre 2026, les 38 tests du serveur passent. Le même jour, un essai à l'ENEAM a réussi avec deux étudiants, chacun sur
son téléphone Android (rapport, section 11).

## Équipe et responsabilités prévues

| Membre | Responsabilité |
|---|---|
| DOSSOUMOUN Paul-Hénoc | serveur : données, connexion, import, export, tableaux de bord |
| MONDEGNON Albéric | serveur : séances et pointage sécurisé |
| YARO Zyadath | application mobile : socle et espace étudiant |
| AÏLEROU Halimatou (Saandiyath) | application mobile : espaces enseignant et administrateur, documents |
