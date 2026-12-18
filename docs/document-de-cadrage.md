# Document de cadrage – Plateforme de gestion des présences (Groupe 10)

**Équipe :** Hénoc (P1), Albéric (P2), Zyadath (P3), Saandiyath (P4)  
**Thème :** Plateforme de gestion des présences au cours avec géolocalisation, empreinte digitale, vérification à double facteur et mesures de sécurité  
**Échéance :** rendu lundi (7 jours de travail)  
**Version :** 2, du 18 décembre 2026

**Ce qui change par rapport à la version 1**

- Pointage par **code QR** affiché par l'enseignant, renouvelé toutes les 2 minutes. Il était en perspectives.
- Code par e-mail (OTP) demandé **à la connexion** de l'étudiant, et non plus en classe.
- Zone de pointage **fixe : 120 m autour de l'ENEAM**, pour toutes les salles.
- La partie serveur du QR et de l'OTP à la connexion passe de P2 à **P1**.
- Le contrat d'API correspond aux routes réellement codées, avec leur état.
- **Guide pour le frontend** en section 15 : fichiers à créer, et chaque processus relié au backend.
- Vérification locale sur le téléphone : **empreinte, visage ou code de déverrouillage**, et non plus l'empreinte seule.

## 1. Contexte et problématique

L'appel manuel et les feuilles d'émargement sont lents et facilement fraudés : signature par procuration, présence déclarée à distance, listes perdues ou falsifiées. Le projet vise une plateforme qui garantit qu'un étudiant est **réellement présent, en personne, au moment du cours**.

## 2. Objectifs

**Objectif général :** concevoir et réaliser une application de gestion des présences sécurisée.

**Objectifs spécifiques**

- Vérifier la présence par code QR, géolocalisation, vérification locale (empreinte, visage ou code du téléphone) et double facteur.
- Empêcher les fraudes courantes (faux GPS, deuxième téléphone, pointage hors créneau, doublon, photo du QR).
- Importer les emplois du temps, exporter les listes de présences, fournir un tableau de bord.
- Tracer chaque pointage (journal d'audit).

## 3. Périmètre

### Inclus (version à rendre)

1. Authentification et rôles : étudiant, enseignant, administrateur. Pour l'étudiant, mot de passe puis code par e-mail.
2. Données de base : filières, cours, salles (avec coordonnées GPS), étudiants, inscriptions.
3. Import des emplois du temps par fichier CSV/Excel à modèle fixe.
4. Séances de présence : ouverture et clôture par l'enseignant, affichage du code QR.
5. Pointage étudiant sécurisé : code QR + géolocalisation + vérification locale + appareil enregistré.
6. Consultation : liste des présences par séance, historique de l'étudiant.
7. Export des listes de présences (PDF et CSV).
8. Tableau de bord minimal par rôle (3 à 5 indicateurs, 1 à 2 graphiques).
9. Sécurité minimale démontrable (voir section 5).

### Exclu (cité en perspectives)

- Justificatifs d'absence, notifications push, alertes de seuil d'absences.
- Détection avancée de faux GPS, reconnaissance faciale faite par le serveur, lecteur d'empreintes matériel.
- Import en masse des étudiants, emploi du temps depuis PDF ou image.
- Mode hors-ligne.

## 4. Fonctionnalités par acteur

| Acteur | Fonctionnalités |
|---|---|
| Administrateur | Gérer cours, salles, étudiants ; importer l'emploi du temps ; tableau de bord global ; exports |
| Enseignant | Ouvrir/clôturer une séance ; **afficher le code QR** ; voir les présences en direct ; repérer les pointages « suspects » ; exporter ; tableau de bord de ses cours |
| Étudiant | Se connecter (mot de passe + OTP) ; pointer (**QR**, GPS et vérification locale) ; consulter son historique et son assiduité |

### Déroulement d'un pointage

1. L'enseignant ouvre la séance. Son écran (téléphone ou projecteur) affiche un code QR qui change toutes les 2 minutes.
2. L'étudiant se connecte avec son mot de passe, puis le code reçu par e-mail.
3. Il choisit le cours et scanne le code QR.
4. Le téléphone relève sa position et demande à l'étudiant son empreinte, son visage ou le code du téléphone.
5. Le serveur vérifie toutes les règles ci-dessous, puis confirme la présence.

## 5. Exigences de sécurité

### Règle de validation d'un pointage

Un pointage est accepté **uniquement si toutes les conditions suivantes sont vraies**, vérifiées **côté serveur** :

1. Utilisateur authentifié et OTP vérifié à la connexion.
2. Séance ouverte, dans le créneau horaire du cours.
3. Étudiant inscrit au cours.
4. Code QR valide : signé par le serveur, propre à cette séance et toujours d'actualité.
5. Position GPS à 120 m au plus de l'ENEAM (distance calculée par la formule de Haversine) et précision acceptable (50 m au plus).
6. Appareil enregistré pour ce compte (ID appareil + signature de la requête).
7. Aucun pointage déjà enregistré pour cette séance.

Si une condition échoue, le pointage est refusé ou marqué « suspect » pour contrôle par l'enseignant, et l'événement est journalisé avec son motif (`appareil`, `inscription`, `seance`, `qr`, `position` ou `doublon`).

### Mesures retenues

- Mots de passe hachés (bcrypt/Argon2), jetons d'API (Laravel Sanctum), verrouillage après échecs répétés.
- OTP à 6 chiffres envoyé par e-mail depuis l'adresse du projet, demandé aux étudiants seulement, valable 5 minutes, bloqué après 5 erreurs. Avant sa vérification, le jeton de l'étudiant ne donne accès à rien d'autre.
- Code QR renouvelé toutes les 2 minutes. L'ancien reste accepté 30 secondes, le temps de vérifier la position et l'identité. Il ne doit pas être imprimé.
- Vérification locale par le téléphone (`local_auth`) : empreinte, visage ou code de déverrouillage. Tout reste sur le téléphone, le serveur ne reçoit et ne stocke aucune de ces données.
- Un appareil par compte ; tout changement est soumis à validation de l'administrateur.
- Rôles et autorisations (un enseignant n'accède qu'à ses cours).
- Validation des entrées, limitation de débit, HTTPS.
- Journal d'audit (qui, quand, où, résultat).

### Limites assumées (à discuter dans le rapport)

- Le GPS en salle fermée est imprécis. La zone couvre donc tout l'établissement (coins du campus à 94 m au plus, rayon de 120 m) : elle prouve la présence à l'ENEAM, pas dans la salle. C'est le code QR qui rattache l'étudiant à la salle.
- Une photo du QR envoyée à un ami sur le campus peut fonctionner pendant 2 min 30 au plus.
- La vérification locale se fait uniquement dans l'application : le serveur ne peut pas la contrôler. Il vérifie que le téléphone est celui enregistré pour l'étudiant.
- Le code du téléphone peut être confié à un ami, contrairement à l'empreinte. On l'accepte pour ne pas bloquer les téléphones sans capteur.
- Téléphone sans aucun verrouillage : l'étudiant doit d'abord définir un code dans les réglages de son téléphone.

## 6. Choix techniques

| Couche | Choix |
|---|---|
| Application mobile | Flutter (projet Flutter, langage Dart) |
| Backend / API | Laravel + Sanctum |
| Base de données | MySQL |
| Packages Flutter | `dio`, `flutter_secure_storage`, `geolocator`, `local_auth`, `device_info_plus`, `file_picker`, `fl_chart`, `provider`, `uuid` (identifiant du téléphone), et pour le QR `mobile_scanner` (lecture) et `qr_flutter` (affichage) |
| Packages Laravel | `maatwebsite/excel` (import/export), `barryvdh/laravel-dompdf` (PDF) |

**Pourquoi un backend séparé :** l'application tourne sur le téléphone de l'étudiant et peut être modifiée par lui. Les règles de sécurité doivent donc s'exécuter sur un serveur qu'il ne contrôle pas, et la base de données doit être partagée entre tous les utilisateurs.

**Organisation du dépôt :**

    presence-app/
      backend/   (Laravel)
      mobile/    (Flutter)
      docs/      (ce document et la documentation de l'API)

## 7. Modèle de données (tables principales)

`users` (avec rôle), `filieres`, `salles` (latitude, longitude, rayon), `cours`, `creneaux`, `inscriptions`, `seances`, `presences`, `appareils`, `otp_codes`, `audit_logs`.

Le code QR n'a pas de table : le serveur le calcule et le vérifie avec sa clé secrète.

## 8. Répartition des tâches

### P1 – Hénoc : backend données, import, export, tableau de bord

- Migrations : filières, salles, cours, créneaux, inscriptions.
- Modèles : Filiere, Salle, Cours, Creneau, Inscription.
- Contrôleurs API : AuthController, CoursController, SalleController, EtudiantController, ImportEmploiTempsController, ExportPresenceController, DashboardController.
- `EmploiTempsImport.php`, `PresencesExport.php`, vue `presences_pdf.blade.php`.
- `DemoSeeder.php` (données de démonstration).
- **Repris de P2 :** code QR côté serveur (QrService, route du QR, contrôle au pointage), OTP à la connexion (OtpController, OtpService, EnsureOtpVerified) et zone fixe autour de l'ENEAM.

### P2 – Albéric : backend séances et pointage sécurisé

- Migrations : seances, presences, appareils, otp_codes, audit_logs.
- Modèles : Seance, Presence, Appareil, OtpCode, AuditLog.
- Contrôleurs : SeanceController, PointageController, AppareilController.
- Services : GeoService (Haversine), PointageService (règle de validation).
- Middlewares : EnsureRole, EnsureDeviceRegistered ; PointageRequest.

### P3 – Zyadath : Flutter base et espace étudiant

Noms et emplacements exacts des fichiers : section 15.1.

- `main.dart`, `core/` (api_client, secure_storage, constants, router).
- Services : auth, location (geolocator), vérification locale (local_auth), device, pointage, **lecture du QR (mobile_scanner)**.
- Modèles : user, seance, presence.
- Écrans : login, OTP **(juste après le login, voir le guide de la section 15)**, accueil étudiant, pointage (**QR**, puis GPS, puis vérification locale, puis envoi), historique, tableau de bord étudiant.
- **Vérification locale avec `local_auth`**, juste avant l'envoi du pointage : accepter l'empreinte, le visage ou le code du téléphone, donc ne pas se limiter à la biométrie (laisser `biometricOnly` à `false`). Si elle échoue ou est annulée, ne rien envoyer. Aucun changement au backend.
- **À livrer dès le jour 1 : `core/` et le login**, pour débloquer P4.

### P4 – Saandiyath : Flutter enseignant/admin et documents

Noms et emplacements exacts des fichiers : section 15.1.

- Connexion des enseignants et de l'administrateur : sans code e-mail (voir le guide de la section 15).
- Écrans enseignant : accueil, ouvrir une séance, **affichage du QR (qr_flutter), redemandé au serveur à chaque expiration**, présences d'une séance, export, tableau de bord (fl_chart).
- Écrans admin : import emploi du temps (file_picker), gestion cours, gestion étudiants, gestion salles, tableau de bord.
- Services : seance, export, import, dashboard, gestion ; widgets : stat_card, presence_tile, chart_widgets.
- Documents : diagrammes UML (cas d'utilisation, classes, séquence du pointage **avec le QR**), MCD, rédaction du rapport.

## 9. Contrat d'API

Détail des champs et des réponses : `docs/api-p1.md`. Toutes les routes commencent par `/api`. La section 15 explique quelle page utilise quelle route.

| Route | Responsable | État |
|---|---|---|
| `POST /login`, `POST /logout`, `GET /me` | P1 | Fait |
| `POST /otp/send`, `POST /otp/verify` | P1 (repris de P2) | Fait |
| `GET /seances/{id}/qr` | P1 (repris de P2) | Fait |
| `POST /appareils`, `DELETE /users/{id}/appareil` | P2 | Fait |
| `GET /seances`, `POST /seances/{id}/ouvrir`, `POST /seances/{id}/fermer` | P2 | Fait |
| `POST /seances/{id}/pointer` (qr, latitude, longitude, precision ; en-tête X-Appareil-Id) | P2, QR par P1 | Fait |
| `POST /seances` (créer une séance) | P2 | **À faire** |
| `GET /seances/{id}/presences`, `GET /mes-presences` | P2 | **À faire** |
| `POST /import/emploi-temps` | P1 | Fait |
| `GET /export/seances/{id}?format=pdf\|csv` | P1 | Fait |
| `GET /dashboard/etudiant`, `/enseignant`, `/admin` | P1 | Fait |
| CRUD `/cours`, `/salles`, `/etudiants` ; `GET /filieres`, `GET /enseignants` | P1 | Fait |

Modèle de fichier d'import : `code_cours | intitulé | filière | enseignant_email | jour | heure_début | heure_fin | salle`. Les coordonnées GPS sont rattachées à la salle (ENEAM par défaut).

### Écarts restants entre ce document et le code (P2)

- Les trois routes « À faire » ci-dessus.
- La signature de la requête : seul l'identifiant de l'appareil est vérifié.
- Le statut « suspect » : un pointage non conforme est toujours refusé et journalisé.
- L'heure de début : un enseignant peut ouvrir sa séance en avance, et le pointage fonctionne alors avant le début du cours. L'heure de fin, elle, est contrôlée.
- La liste `GET /seances` ne montre que les séances non terminées de l'enseignant ou de l'étudiant connecté. L'administrateur n'y voit rien, alors qu'il a besoin du numéro d'une séance pour l'exporter.

## 10. Planning (7 jours)

| Jours | Objectifs |
|---|---|
| 1-2 | Migrations fusionnées, login fonctionnel, `DemoSeeder`, squelette Flutter, contrat d'API figé |
| 3-4 | Séance + pointage de bout en bout, puis QR, vérification locale, OTP et vérification de distance |
| 5 | Consultation, import, export, tableau de bord ; tests sur vrais téléphones |
| 6-7 | Correction des bogues, scénario de démonstration, rapport, captures d'écran |

**Points de synchronisation :** fin J1 (base + login), fin J3 (pointage complet même sans vérification locale ni OTP), fin J5 (tout intégré).

**Ordre de priorité en cas de retard :** 1) pointage sécurisé, 2) import des emplois du temps, 3) export (CSV puis PDF), 4) tableau de bord réduit.

## 11. Organisation du travail

- Un seul dépôt Git, une branche par sujet (`feature/p1-...`), fusion dans `main` par pull request, aucun travail direct sur `main`. La branche `dev` prévue en version 1 n'a pas été créée.
- Le projet Flutter est créé par une seule personne (P3) puis cloné par les autres.
- Tests sur téléphone réel (câble USB, mode développeur) ; backend joint via l'IP du PC (`php artisan serve --host=0.0.0.0`).
- **Définition de « terminé » :** code relu et fusionné dans `main`, testé sur téléphone, endpoint documenté, aucune règle de sécurité uniquement côté client.

## 12. Scénario de démonstration

1. Pointage réussi (QR affiché, bonne position, bon appareil, OTP et vérification locale valides).
2. Pointage refusé hors de la zone.
3. Pointage refusé depuis un deuxième téléphone.
4. Pointage refusé avec un ancien QR (photo prise plus de 2 min 30 avant).
5. Pointage refusé hors créneau ou en doublon.
6. Export PDF de la liste et affichage du tableau de bord.

## 13. Risques et parades

| Risque | Parade |
|---|---|
| Retard dû au délai d'une semaine | Périmètre figé, perspectives pour tout le reste |
| Blocage front/back | Contrat d'API figé, `DemoSeeder` et login livrés tôt |
| GPS ou vérification locale instables sur émulateur | Tests sur vrais téléphones dès le jour 3 |
| E-mails OTP non reçus | Compte Gmail du projet configuré et testé ; regarder aussi les spams |
| Conflits Git | Une branche par sujet, fusions fréquentes |
| Rapport négligé | P4 rédige en parallèle du code |

## 14. Livrables

- Application mobile Flutter et API Laravel fonctionnelles.
- Rapport avec diagrammes UML, MCD, matrice menaces / contre-mesures.
- Jeu de données de démonstration et scénario de démonstration.

## 15. Guide pour le frontend (P3 et P4)

Ce guide relie chaque page de l'application au backend déjà écrit par Hénoc et Albéric. Les réponses montrées ici ont été relevées sur le vrai serveur.

### 15.1 Où créer les fichiers

Tout le frontend se crée dans **`mobile/lib/`**. Il n'y a **rien à créer dans `backend/`** : les fichiers cités pour P1 et P2 à la section 8 existent déjà et servent de référence.

**Zyadath (P3)**

    mobile/lib/
      main.dart
      core/
        api_client.dart         dio : adresse du serveur, jeton, erreurs
        secure_storage.dart     garde le jeton et l'identifiant du téléphone
        constants.dart          adresse du serveur
        router.dart             choisit l'accueil selon le rôle
      models/
        user.dart
        seance.dart
        presence.dart
      services/
        auth_service.dart       login, code, déconnexion
        device_service.dart     identifiant du téléphone
        location_service.dart   position GPS (geolocator)
        biometric_service.dart  vérification locale (local_auth)
        pointage_service.dart   envoi du pointage
      screens/auth/
        login_screen.dart
        otp_screen.dart
      screens/etudiant/
        etudiant_home_screen.dart
        scan_qr_screen.dart
        pointage_screen.dart
        historique_screen.dart
        etudiant_dashboard_screen.dart

**Saandiyath (P4)**

    mobile/lib/
      models/
        cours.dart
        etudiant.dart
        salle.dart
      services/
        seance_service.dart     séances, ouverture, QR, fermeture
        export_service.dart
        import_service.dart
        dashboard_service.dart
        gestion_service.dart    cours, étudiants, salles
      screens/enseignant/
        enseignant_home_screen.dart
        seance_qr_screen.dart
        seance_presences_screen.dart
        export_screen.dart
        enseignant_dashboard_screen.dart
      screens/admin/
        admin_home_screen.dart
        import_screen.dart
        cours_screen.dart
        etudiants_screen.dart
        salles_screen.dart
        admin_dashboard_screen.dart
      widgets/
        stat_card.dart
        presence_tile.dart
        chart_widgets.dart

P4 utilise `core/`, `user.dart` et `seance.dart` écrits par P3, sans les recopier.

### 15.2 Règles communes à toutes les pages

- **Adresse du serveur :** `http://IP_DU_PC:8000/api` sur un vrai téléphone, `http://10.0.2.2:8000/api` sur l'émulateur Android. Lancer le serveur avec `php artisan serve --host=0.0.0.0`.
- **En-têtes de chaque requête :** `Accept: application/json` et, après la connexion, `Authorization: Bearer <token>`.
- **Erreurs :** la réponse contient `message`. Nos propres messages sont en français et peuvent s'afficher tels quels. Ceux de Laravel sont en anglais : champ mal rempli (`422` avec `errors`), jeton invalide (`401`), élément introuvable (`404`), trop de requêtes (`429`). Pour ceux-là, écrire le texte dans l'application.
- **Dates :** le serveur envoie l'heure UTC (`2026-12-18T20:58:04.000000Z`). Convertir avec `DateTime.parse(...).toLocal()`.
- **Jeton refusé** (`401` hors de `/login`) : effacer le jeton et revenir à la page de connexion.

### 15.3 Connexion (toutes et tous)

**Pages :** `login_screen.dart`, `otp_screen.dart`. **Backend :** `AuthController`, `OtpController`, `OtpService`.

1. La page « Connexion » envoie l'adresse e-mail et le mot de passe à `POST /login`.

       Envoi    { "email": "...", "password": "..." }
       Réponse  { "token": "1|iqTO...", "otp_requis": true,
                  "user": { "id": 4, "name": "Étudiant 1",
                            "email": "...", "role": "etudiant" } }

2. Si `otp_requis` vaut `false` (enseignant, administrateur) : garder le jeton et ouvrir l'accueil du rôle.
3. Si `otp_requis` vaut `true` (étudiant) : ouvrir la page « Code ». Le serveur vient d'envoyer un code à 6 chiffres à l'étudiant, depuis l'adresse Gmail du projet.
4. Envoyer le code à `POST /otp/verify`, avec le premier jeton dans `Authorization`. La réponse contient un **nouveau jeton**, qui remplace le premier.

       Envoi    { "code": "123456" }
       Réponse  { "token": "2|DLuL...", "user": { ... } }

5. Garder le jeton final dans `flutter_secure_storage`. Au prochain démarrage, `GET /me` redonne l'utilisateur et son rôle, sans nouvelle connexion.
6. Déconnexion : `POST /logout`, puis effacer le jeton du téléphone.

Le code est valable 5 minutes. Prévoir un bouton « Renvoyer le code » (`POST /otp/send`, une fois par minute) et un rappel de regarder dans les spams.

| Réponse | Signification |
|---|---|
| `401` sur `/login` | Adresse ou mot de passe incorrect |
| `429` sur `/login` | Trop d'essais : blocage de 15 minutes après 5 échecs |
| `422` sur `/otp/verify` | Code faux ou expiré. Après 5 erreurs, en demander un nouveau |
| `429` sur `/otp/send` | Attendre une minute |
| `403` sur une autre route | Code pas encore validé, ou action interdite à ce rôle |

### 15.4 Enregistrer le téléphone (étudiant)

**Fichier :** `device_service.dart`, sans page. **Backend :** `AppareilController`, `EnsureDeviceRegistered`.

1. Au premier lancement, créer un identifiant unique avec le package `uuid` et le garder dans `flutter_secure_storage`. Ne pas utiliser le champ `id` de `device_info_plus` sur Android : deux téléphones du même modèle peuvent avoir le même.
2. Juste après la validation du code e-mail, envoyer `{ "identifiant": "..." }` à `POST /appareils`. On peut refaire cet appel à chaque connexion, le résultat est le même.
3. Garder cet identifiant à la déconnexion, car le téléphone reste lié au compte.

Un `403` signifie que le compte est déjà lié à un autre téléphone, ou ce téléphone à un autre compte. L'administrateur peut détacher l'ancien téléphone (voir 15.8). C'est aussi nécessaire après une réinstallation qui a effacé l'identifiant.

### 15.5 Ouvrir une séance et afficher le QR (enseignant)

**Pages :** `enseignant_home_screen.dart`, `seance_qr_screen.dart`. **Backend :** `SeanceController`, `QrService`.

1. L'accueil affiche `GET /seances` : les séances en cours ou à venir de ses cours.

       Réponse  [ { "id": 1, "debut": "...", "fin": "...",
                    "ouverte_a": null, "fermee_a": null,
                    "cours": { "code": "INF101",
                               "intitule": "Développement mobile" } } ]

2. L'état se lit dans deux champs. `ouverte_a` vide : bouton « Ouvrir ». `ouverte_a` rempli et `fermee_a` vide : bouton « Afficher le QR ». `fermee_a` rempli : séance terminée.
3. « Ouvrir » appelle `POST /seances/{id}/ouvrir`, sans rien envoyer. Le serveur fixe lui-même la zone de 120 m.
4. La page du QR appelle `GET /seances/{id}/qr`, dessine `contenu` avec `qr_flutter`, puis rappelle la route après `expire_dans` secondes.

       Réponse  { "contenu": "PRESENCE:1:bcf39f8a...", "expire_dans": 115 }

5. « Fermer » appelle `POST /seances/{id}/fermer`. Une séance fermée ne peut pas être rouverte : demander une confirmation.

Garder l'écran allumé et lumineux pendant l'affichage. Un `409` signifie que la séance n'est pas ouverte, ou qu'elle est déjà ouverte ou terminée.

### 15.6 Pointer (étudiant)

**Pages :** `etudiant_home_screen.dart`, `scan_qr_screen.dart`, `pointage_screen.dart`. **Backend :** `PointageController`, `PointageRequest`, `PointageService`, `GeoService`.

1. L'accueil affiche `GET /seances` : les séances des cours où l'étudiant est inscrit. Le bouton « Pointer » n'est actif que si `ouverte_a` est rempli et `fermee_a` vide.
2. L'étudiant scanne le QR avec `mobile_scanner`. Garder le texte lu sans le modifier.
3. Relever la position avec `geolocator`, en haute précision. Si `accuracy` dépasse 50 m, proposer de réessayer, car le serveur refusera.
4. Lancer la vérification locale avec `local_auth` : empreinte, visage ou code du téléphone. Si elle échoue, ne rien envoyer.
5. Envoyer le pointage à `POST /seances/{id}/pointer`, avec l'en-tête `X-Appareil-Id` qui contient l'identifiant du téléphone.

       En-tête  X-Appareil-Id: <identifiant du téléphone>
       Envoi    { "qr": "PRESENCE:1:bcf39f8a...", "latitude": 6.3643,
                  "longitude": 2.4085, "precision": 12.5 }
       Réponse  201 { "id": 1, "seance_id": 1,
                      "pointee_a": "2026-12-18T20:58:05.000000Z", ... }

Ces étapes doivent rester rapides : un QR remplacé n'est plus accepté que pendant 30 secondes.

| Réponse | Signification | Que proposer |
|---|---|---|
| `201` | Présence enregistrée | Message de réussite avec l'heure |
| `403` | Téléphone non reconnu, ou étudiant non inscrit au cours | Voir l'administrateur |
| `409` | Séance non ouverte ou terminée, ou présence déjà enregistrée | Retour à l'accueil |
| `422` | QR expiré, hors de la zone, ou position trop imprécise | Scanner ou se localiser de nouveau |

### 15.7 Présences, historique et export

| Page | Route | État du backend |
|---|---|---|
| `seance_presences_screen.dart` (enseignant) | `GET /seances/{id}/presences` | **À faire par Albéric** |
| `historique_screen.dart` (étudiant) | `GET /mes-presences` | **À faire par Albéric** |
| `export_screen.dart` (enseignant, administrateur) | `GET /export/seances/{id}?format=pdf` ou `csv` | Fait |

- Pour les deux premières pages, fixer avec Albéric le contenu des réponses avant de coder. En attendant, l'étudiant peut déjà voir ses présences et absences par cours avec `GET /dashboard/etudiant`.
- L'export renvoie un **fichier**, pas du JSON : avec `dio`, demander `ResponseType.bytes`, puis enregistrer le fichier.
- `GET /seances` ne montre pas les séances terminées. L'enseignant trouve les numéros des dernières séances dans `dernieres_seances` de `GET /dashboard/enseignant`. L'administrateur n'a pas encore de liste de séances (voir les écarts de la section 9).

### 15.8 Gestion et import (administrateur)

**Pages :** `cours_screen.dart`, `etudiants_screen.dart`, `salles_screen.dart`, `import_screen.dart`. **Backend :** `CoursController`, `EtudiantController`, `SalleController`, `ImportEmploiTempsController`, `AppareilController`.

Pour chaque ressource : `GET /x` (liste), `POST /x` (ajouter), `PUT /x/{id}` (modifier, seulement les champs changés), `DELETE /x/{id}` (supprimer).

| Page | Route | Champs du formulaire |
|---|---|---|
| Cours | `/cours` | `code`, `intitule`, `filiere_id`, `enseignant_id` |
| Étudiants | `/etudiants` | `name`, `email`, `password` (8 caractères au moins), `cours_ids` (liste des cours suivis) |
| Salles | `/salles` | `nom` seulement : la position de l'ENEAM est mise par défaut |

- **Formulaire d'un cours :** remplir les listes de choix avec `GET /filieres` et `GET /enseignants`.
- **Formulaire d'un étudiant :** `cours_ids` remplace toutes ses inscriptions. Envoyer la liste complète, ou ne pas envoyer ce champ.
- **Changement de téléphone :** sur la fiche de l'étudiant, un bouton appelle `DELETE /users/{id}/appareil`. Le prochain téléphone connecté sera enregistré.
- **Suppression refusée (`409`) :** le cours a déjà des séances, ou l'étudiant des présences.
- **Import :** choisir un fichier CSV ou XLSX avec `file_picker` et l'envoyer à `POST /import/emploi-temps` en `multipart/form-data`, dans le champ `fichier`. En cas d'erreur, rien n'est enregistré et `errors` donne les lignes à corriger. Les salles et les enseignants doivent déjà exister.
- L'application ne crée pas de compte enseignant : aucune route n'est prévue. Utiliser ceux de la démonstration.

### 15.9 Tableaux de bord

**Backend :** `DashboardController`. Les cartes (`stat_card.dart`) viennent de `indicateurs`, les graphiques (`chart_widgets.dart`, avec `fl_chart`) des autres listes.

| Route | Cartes | Graphiques |
|---|---|---|
| `GET /dashboard/etudiant` | `cours_suivis`, `seances_terminees`, `presences`, `absences`, `taux_presence` | `par_cours` |
| `GET /dashboard/enseignant` | `cours`, `etudiants`, `seances_terminees`, `taux_presence` | `par_cours`, `dernieres_seances` |
| `GET /dashboard/admin` | `etudiants`, `enseignants`, `cours`, `taux_presence`, `pointages_refuses` (7 jours) | `par_filiere`, `presences_par_jour` (7 jours) |

Les taux sont en pourcentage. Ils valent `null` tant qu'aucune séance n'est terminée : afficher « – ».

### 15.10 Réglages du téléphone

- **Android**, dans `AndroidManifest.xml` : autorisations `INTERNET`, `CAMERA`, `ACCESS_FINE_LOCATION`, `ACCESS_COARSE_LOCATION` et `USE_BIOMETRIC`. Pour `local_auth`, `MainActivity` doit hériter de `FlutterFragmentActivity`.
- **iPhone**, dans `Info.plist` : textes expliquant l'usage de la caméra, de la position et de Face ID.
- Prévoir un message clair si l'utilisateur refuse la caméra ou la position, ou si le téléphone n'a aucun verrouillage.

### 15.11 Données de test

**Envoi des codes**, réglé dans `backend/.env`, qui ne va jamais sur GitHub :

- `MAIL_MAILER=log`, par défaut : aucun e-mail ne part, le code s'écrit dans `backend/storage/logs/laravel.log`. Cela suffit pour développer.
- `MAIL_MAILER=smtp` : envoi réel par Gmail, avec `MAIL_USERNAME` (adresse du projet) et `MAIL_PASSWORD` (mot de passe d'application). Déjà configuré et testé sur le PC de Hénoc.

| Rôle | Adresse |
|---|---|
| Administrateur | `admin@example.com` |
| Enseignants | `enseignant1@example.com`, `enseignant2@example.com` |
| Étudiants, en mode `log` | `etudiant1@example.com` à `etudiant10@example.com` |
| Étudiants, en mode `smtp` | l'adresse du projet avec `+etudiant1` à `+etudiant10` avant le `@`. Tous les codes arrivent dans la boîte du projet |

Le mot de passe commun est dans `backend/database/seeders/DemoSeeder.php`. Choisir le mode d'envoi avant de créer les comptes.

Une séance de démonstration dure 2 heures. Pour créer les comptes, ou de nouvelles séances quand les anciennes sont terminées, lancer depuis `backend` :

    php artisan db:seed --class=DemoSeeder

Pour pointer pendant les tests hors de l'ENEAM, régler une position simulée dans l'émulateur (6.3643, 2.4085), ou changer `PRESENCE_LATITUDE` et `PRESENCE_LONGITUDE` dans son propre `backend/.env` avant d'ouvrir la séance.
