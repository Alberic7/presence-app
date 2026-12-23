# API de la plateforme de gestion des présences

Ce document décrit toutes les routes du serveur (`backend/routes/api.php` et `backend/routes/pointage.php`).

Toutes les routes commencent par `/api`. Envoyer `Accept: application/json` et, sauf pour `/login`,
`Authorization: Bearer <token>`.

## Connexion

| Route | Corps | Réponse |
|---|---|---|
| `POST /login` | `email`, `password` | `{ token, otp_requis, user }` |
| `POST /otp/verify` | `code` (6 chiffres) | `{ token, user }` : nouveau jeton, qui remplace le premier |
| `POST /otp/send` | aucun | renvoie un code, au plus un par minute |
| `POST /logout` | aucun | 204 |
| `GET /me` | aucun | utilisateur connecté, avec `role` : `etudiant`, `enseignant` ou `admin` |

**Étudiant** (`otp_requis: true`) : un code part par e-mail dès `/login`. Le premier jeton ne permet que `/otp/verify`,
`/otp/send` et `/logout` ; les autres routes répondent 403. Garder ensuite le jeton renvoyé par `/otp/verify`.
Le code est valable 5 minutes et bloqué après 5 erreurs. **Enseignant et admin** : le jeton de `/login` suffit.

En développement (`MAIL_MAILER=log`), aucun e-mail ne part : le code est écrit dans `backend/storage/logs/laravel.log`. Pour un envoi réel par Gmail, remplir `MAIL_USERNAME` et `MAIL_PASSWORD` (mot de passe d'application) dans `backend/.env`, puis mettre `MAIL_MAILER=smtp`. Ce fichier ne va jamais sur GitHub.

`POST /connexion`, l'ancien nom de `/login`, fonctionne encore.

Après 5 échecs, le compte est bloqué 15 minutes pour l'adresse IP concernée (429).

## Code QR et pointage

| Route | Rôle | Corps | Réponse |
|---|---|---|---|
| `GET /seances` | tous | aucun | séances en cours ou à venir de ses cours (tous les cours pour l'admin) |
| `GET /seances?terminees=1` | tous | aucun | 50 dernières séances terminées, de la plus récente à la plus ancienne |
| `POST /seances` | enseignant du cours | `cours_id`, `debut`, `fin` (dates ISO 8601 avec fuseau) | 201, séance à ouvrir |
| `POST /seances/{id}/ouvrir` | enseignant du cours | aucun | séance |
| `GET /seances/{id}/qr` | enseignant du cours | aucun | `{ contenu, expire_dans }` |
| `POST /seances/{id}/fermer` | enseignant du cours | aucun | séance |
| `GET /seances/{id}/presences` | admin, enseignant du cours | aucun | `{ seance, total, presents, etudiants }`, absents compris |
| `GET /mes-presences` | étudiant | aucun | ses 100 dernières présences, de la plus récente à la plus ancienne : `[ { id, seance_id, cours, debut, pointee_a } ]` |
| `POST /appareils` | étudiant | `identifiant` | appareil lié au compte |
| `DELETE /users/{id}/appareil` | admin | aucun | 204 ; le prochain téléphone connecté sera enregistré à la place |
| `POST /seances/{id}/pointer` | étudiant inscrit | `qr`, `latitude`, `longitude`, `precision`, et l'en-tête `X-Appareil-Id` | 201, présence |

- **Enseignant (P4)** : transformer `contenu` en QR (`qr_flutter`), puis rappeler la route après `expire_dans` secondes
  (120 au plus).
- **Étudiant (P3)** : envoyer dans `qr` le texte scanné (`mobile_scanner`), sans le modifier. Un ancien QR reste accepté
  30 secondes après le changement.
- Création refusée : 409 si le cours a déjà une séance non fermée à cette heure, 422 si `fin` est passée ou avant `debut`.
- `GET /seances/{id}/presences` : `seance` contient `{ id, cours, debut, fin }` et chaque ligne de `etudiants`
  `{ id, nom, present, pointee_a }`, avec `pointee_a` à `null` pour un absent.
- `POST /appareils` peut être refait sans effet avec le même identifiant. Il répond 403 si le compte est déjà lié à un autre
  téléphone, ou si ce téléphone est lié à un autre compte.
- Refus du pointage : 403 (non inscrit ou appareil non reconnu), 409 (séance non ouverte ou terminée, présence déjà
  enregistrée), 422 (QR invalide ou expiré, position hors zone ou précision de plus de 50 m).

## Gestion

Chaque ressource suit le même schéma : `GET /x` (liste), `POST /x`, `GET /x/{id}`, `PUT /x/{id}`,
`DELETE /x/{id}`. En modification, n'envoyer que les champs à changer.

| Ressource | Lecture | Écriture | Champs |
|---|---|---|---|
| `/cours` | admin, enseignant (ses cours) | admin | `code`, `intitule`, `filiere_id`, `enseignant_id` |
| `/salles` | admin, enseignant | admin | `nom`, et facultatifs : `latitude` avec `longitude` (ENEAM par défaut), `rayon` (10 à 200 m, 120 par défaut) |
| `/etudiants` | admin | admin | `name`, `email`, `password` (8 caractères minimum), `cours_ids` (facultatif) |

- `cours_ids` remplace toutes les inscriptions de l'étudiant. Si le champ est absent, elles ne changent pas.
- La zone de pointage est fixe : 120 m autour de l'ENEAM pour toutes les séances (`config/presence.php`).
  `POST /seances/{id}/ouvrir` n'a donc plus besoin de `latitude`, `longitude` ni `rayon`.
- Changer le mot de passe d'un étudiant ferme ses connexions en cours.

Listes de choix pour le formulaire de cours (admin) : `GET /filieres` (`id`, `nom`) et `GET /enseignants` (`id`, `name`, `email`).

## Import de l'emploi du temps

`POST /import/emploi-temps` (admin), en `multipart/form-data`, champ `fichier` : CSV ou XLSX, 2 Mo et 1000 lignes maximum.
Réponse : `{ message, lignes }`.

Première ligne du fichier, avec ou sans accents :

`code_cours | intitulé | filière | enseignant_email | jour | heure_début | heure_fin | salle`

- `jour` : lundi à dimanche, ou 1 à 7. Heures : `08:00`, `8h30` ou heure Excel.
- L'enseignant et la salle doivent déjà exister. Une filière inconnue est créée.
- Tout ou rien : si une ligne est fausse, rien n'est enregistré et `errors` indique les lignes (`ligne 3`, etc.).
- Réimporter met à jour les cours et les créneaux de même jour et même heure de début. Les anciens créneaux absents du
  fichier ne sont pas supprimés.

## Export des présences

`GET /export/seances/{id}?format=pdf` ou `?format=csv` (admin, ou enseignant du cours). La réponse est le fichier à
télécharger : tous les étudiants inscrits, présents ou absents, avec l'heure de pointage.

Les heures sont affichées dans le fuseau `FUSEAU_AFFICHAGE` du `.env` (`Africa/Lagos`, UTC+1, par défaut).

## Tableaux de bord

| Route | Rôle | `indicateurs` | Graphiques |
|---|---|---|---|
| `GET /dashboard/etudiant` | étudiant | `cours_suivis`, `seances_terminees`, `presences`, `absences`, `taux_presence` | `par_cours` |
| `GET /dashboard/enseignant` | enseignant (ses cours) | `cours`, `etudiants`, `seances_terminees`, `taux_presence` | `par_cours`, `dernieres_seances` (10 au plus) |
| `GET /dashboard/admin` | admin | `etudiants`, `enseignants`, `cours`, `taux_presence`, `pointages_refuses` (7 jours) | `par_filiere`, `presences_par_jour` (7 jours) |

- `par_cours` : `{ id, code, intitule, attendues, presences, taux }`. `par_filiere` : `{ id, nom, attendues, presences, taux }`.
- `dernieres_seances` : `{ id, code, debut, attendues, presences, taux }`, de la plus ancienne à la plus récente, `debut` en UTC.
- `presences_par_jour` : `{ date, presences }`, jours sans pointage compris.
- Les taux sont en %. Ils valent `null` tant qu'aucune séance n'est terminée : prévoir l'affichage « – ».
- Une séance compte quand l'enseignant l'a ouverte, puis fermée, ou que son heure de fin est passée.

## Erreurs

| Code | Signification |
|---|---|
| 401 | Non connecté ou identifiants incorrects |
| 403 | Rôle insuffisant, ou code par e-mail pas encore vérifié |
| 404 | Élément introuvable |
| 409 | Action impossible dans l'état actuel, par exemple supprimer un cours qui a des séances |
| 422 | Champs invalides, détail dans `errors` |
| 429 | Trop de requêtes |

Limites par minute : 20 essais sur `/login`, 10 sur `/otp/...`, 30 sur les routes de séances, de pointage, de présences et
d'appareils, 60 sur la gestion, l'import, l'export et les tableaux de bord.

## Installation

Le package Excel demande l'extension PHP `gd`. Si `composer install` la signale comme manquante, retirer le `;` devant
`;extension=gd` dans le `php.ini` indiqué par `php --ini`, puis relancer.
