# Application mobile de gestion des présences

Flutter 3.50 ou plus. Les fichiers suivent la section 15.1 du document de cadrage (`docs/`).

```bash
flutter pub get
flutter run                                                          # émulateur Android
flutter run --dart-define=API_BASE_URL=http://IP_DU_PC:8000/api      # vrai téléphone
```

Le backend doit tourner avec `php artisan serve --host=0.0.0.0`.

## Repères

- `core/session.dart` garde l'utilisateur connecté. `core/router.dart` l'écoute et ouvre la bonne page :
  les écrans n'ont pas à naviguer après une connexion ou une déconnexion.
- Chaque rôle reste dans son espace : `/etudiant/...`, `/enseignant/...`, `/admin/...`.
- `ApiClient` ajoute le jeton tout seul. Une réponse en liste est rangée sous la clé `data`.
- Pour afficher une erreur : `messageErreur(e)`.
- Importer `package:material_ui/material_ui.dart`, et non `package:flutter/material.dart` : les deux
  bibliothèques ne partagent ni le thème ni les dialogues.
- `PageChargee` gère l'attente, l'erreur et l'actualisation d'une page. `DialogueFormulaire` garde la saisie
  si le serveur refuse l'enregistrement.
