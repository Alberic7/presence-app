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
| Packages Flutter | `dio`, `flutter_secure_storage`, `geolocator`, `local_auth`, `device_info_plus`, `file_picker`, `fl_chart`, `provider`, et pour le QR `mobile_scanner` (lecture) et `qr_flutter` (affichage) |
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

- `main.dart`, `core/` (api_client, secure_storage, constants, router).
- Services : auth, location (geolocator), vérification locale (local_auth), device, pointage, **lecture du QR (mobile_scanner)**.
- Modèles : user, seance, presence.
- Écrans : login, OTP **(juste après le login, voir le guide de la section 9)**, accueil étudiant, pointage (**QR**, puis GPS, puis vérification locale, puis envoi), historique, tableau de bord étudiant.
- **Vérification locale avec `local_auth`**, juste avant l'envoi du pointage : accepter l'empreinte, le visage ou le code du téléphone, donc ne pas se limiter à la biométrie (laisser `biometricOnly` à `false`). Si elle échoue ou est annulée, ne rien envoyer. Aucun changement au backend.
- **À livrer dès le jour 1 : `core/` et le login**, pour débloquer P4.

### P4 – Saandiyath : Flutter enseignant/admin et documents

- Connexion des enseignants et de l'administrateur : sans code e-mail (voir le guide de la section 9).
- Écrans enseignant : accueil, ouvrir une séance, **affichage du QR (qr_flutter), redemandé au serveur à chaque expiration**, présences d'une séance, export, tableau de bord (fl_chart).
- Écrans admin : import emploi du temps (file_picker), gestion cours, gestion étudiants, tableau de bord.
- Services : seance, export, import, dashboard ; widgets : stat_card, presence_tile, chart_widgets.
- Documents : diagrammes UML (cas d'utilisation, classes, séquence du pointage **avec le QR**), MCD, rédaction du rapport.

## 9. Contrat d'API

Détail des champs et des réponses : `docs/api-p1.md`. Toutes les routes commencent par `/api`.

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

### Guide pour le frontend : connexion et données de test

**Pages de connexion**

1. Page « Connexion » : adresse e-mail et mot de passe, envoyés à `POST /login`. La réponse contient `token`, `otp_requis` et `user` (avec `role`).
2. Si `otp_requis` vaut `false` (enseignant, administrateur) : garder le jeton et ouvrir l'accueil du rôle.
3. Si `otp_requis` vaut `true` (étudiant) : ouvrir la page « Code ». Le serveur vient d'envoyer un code à 6 chiffres à l'adresse de l'étudiant, depuis l'adresse Gmail du projet.
4. Envoyer le code saisi à `POST /otp/verify`, avec le premier jeton dans l'en-tête `Authorization`. La réponse contient un **nouveau jeton** : il remplace le premier, qui ne marche plus.
5. Garder le jeton final dans `flutter_secure_storage` et l'envoyer à chaque requête : `Authorization: Bearer <token>`, avec `Accept: application/json`.

Le code est valable 5 minutes. Prévoir sur la page un bouton « Renvoyer le code » (`POST /otp/send`), utilisable une fois par minute, et un rappel de regarder dans les spams.

| Réponse du serveur | Message à afficher |
|---|---|
| `401` sur `/login` | Adresse ou mot de passe incorrect |
| `429` sur `/login` | Trop d'essais : compte bloqué 15 minutes après 5 échecs |
| `422` sur `/otp/verify` | Code faux ou expiré. Après 5 erreurs, il faut en demander un nouveau |
| `429` sur `/otp/send` | Attendre une minute avant de redemander un code |
| `403` sur une autre route | Code pas encore validé, ou action interdite à ce rôle |
| `401` sur une autre route | Jeton invalide : revenir à la page « Connexion » |

**Envoi des e-mails** (réglé dans `backend/.env`, qui ne va jamais sur GitHub)

- `MAIL_MAILER=log`, par défaut : aucun e-mail ne part, le code s'écrit dans `backend/storage/logs/laravel.log`. Cela suffit pour développer.
- `MAIL_MAILER=smtp` : envoi réel par Gmail, avec `MAIL_USERNAME` (adresse du projet) et `MAIL_PASSWORD` (mot de passe d'application). Déjà configuré et testé sur le PC de Hénoc.

**Comptes de démonstration**

| Rôle | Adresse |
|---|---|
| Administrateur | `admin@example.com` |
| Enseignants | `enseignant1@example.com`, `enseignant2@example.com` |
| Étudiants, en mode `log` | `etudiant1@example.com` à `etudiant10@example.com` |
| Étudiants, en mode `smtp` | l'adresse du projet avec `+etudiant1` à `+etudiant10` avant le `@`. Tous les codes arrivent dans la boîte du projet |

Le mot de passe commun est dans `backend/database/seeders/DemoSeeder.php`. Choisir le mode d'envoi avant de créer les comptes.

Une séance de démonstration dure 2 heures. Pour créer les comptes, ou de nouvelles séances quand les anciennes sont terminées, lancer depuis `backend` :

    php artisan db:seed --class=DemoSeeder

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
