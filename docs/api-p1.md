# API P1 : connexion, cours, salles, étudiants

Toutes les routes commencent par `/api`. Envoyer `Accept: application/json` et, sauf pour `/login`,
`Authorization: Bearer <token>`.

## Connexion

| Route | Corps | Réponse |
|---|---|---|
| `POST /login` | `email`, `password` | `{ token, user }` |
| `POST /logout` | aucun | 204 |
| `GET /me` | aucun | utilisateur connecté, avec `role` : `etudiant`, `enseignant` ou `admin` |

Après 5 échecs, le compte est bloqué 15 minutes pour l'adresse IP concernée (429).

## Gestion

Chaque ressource suit le même schéma : `GET /x` (liste), `POST /x`, `GET /x/{id}`, `PUT /x/{id}`,
`DELETE /x/{id}`. En modification, n'envoyer que les champs à changer.

| Ressource | Lecture | Écriture | Champs |
|---|---|---|---|
| `/cours` | admin, enseignant (ses cours) | admin | `code`, `intitule`, `filiere_id`, `enseignant_id` |
| `/salles` | admin, enseignant | admin | `nom`, `latitude`, `longitude`, `rayon` (facultatif, 10 à 200 m, 50 par défaut) |
| `/etudiants` | admin | admin | `name`, `email`, `password` (8 caractères minimum), `cours_ids` (facultatif) |

- `cours_ids` remplace toutes les inscriptions de l'étudiant. Si le champ est absent, elles ne changent pas.
- Changer le mot de passe d'un étudiant ferme ses connexions en cours.

## Erreurs

| Code | Signification |
|---|---|
| 401 | Non connecté ou identifiants incorrects |
| 403 | Rôle insuffisant |
| 404 | Élément introuvable |
| 409 | Suppression refusée : salle dans l'emploi du temps, cours avec séances, étudiant avec présences |
| 422 | Champs invalides, détail dans `errors` |
| 429 | Trop de requêtes |
