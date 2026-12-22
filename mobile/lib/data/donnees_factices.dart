const List<Map<String, dynamic>> seancesFactices = [
  {
    'id': 1,
    'debut': '2026-12-19T08:00:00.000000Z',
    'fin': '2026-12-19T10:00:00.000000Z',
    'ouverte_a': null,
    'fermee_a': null,
    'cours': {'code': 'INF101', 'intitule': 'Développement mobile'},
  },
  {
    'id': 2,
    'debut': '2026-12-19T10:00:00.000000Z',
    'fin': '2026-12-19T12:00:00.000000Z',
    'ouverte_a': '2026-12-19T10:03:00.000000Z',
    'fermee_a': null,
    'cours': {'code': 'INF204', 'intitule': 'Base de données'},
  },
  {
    'id': 3,
    'debut': '2026-12-21T08:00:00.000000Z',
    'fin': '2026-12-21T10:00:00.000000Z',
    'ouverte_a': null,
    'fermee_a': null,
    'cours': {'code': 'INF305', 'intitule': 'Sécurité des systèmes'},
  },
];
const Map<String, dynamic> presencesSeanceFactice = {
  'seance': {
    'id': 1,
    'cours': 'Développement mobile',
    'debut': '2026-12-19T08:00:00.000000Z',
    'fin': '2026-12-19T10:00:00.000000Z',
  },
  'total': 4,
  'presents': 3,
  'etudiants': [
    {'id': 4, 'nom': 'Étudiant 1', 'present': true, 'pointee_a': '2026-12-19T08:05:00.000000Z'},
    {'id': 5, 'nom': 'Étudiant 2', 'present': true, 'pointee_a': '2026-12-19T08:07:00.000000Z'},
    {'id': 6, 'nom': 'Étudiant 3', 'present': false, 'pointee_a': null},
    {'id': 7, 'nom': 'Étudiant 4', 'present': true, 'pointee_a': '2026-12-19T08:15:00.000000Z'},
  ],
};

const Map<String, dynamic> dashboardEnseignantFactice = {
  'indicateurs': {
    'cours': 3,
    'etudiants': 52,
    'seances_terminees': 8,
    'taux_presence': 78.5,
  },
  'par_cours': [
    {'id': 1, 'code': 'INF101', 'intitule': 'Développement mobile', 'attendues': 200, 'presences': 170, 'taux': 85.0},
    {'id': 2, 'code': 'INF204', 'intitule': 'Base de données', 'attendues': 150, 'presences': 105, 'taux': 70.0},
    {'id': 3, 'code': 'INF305', 'intitule': 'Sécurité des systèmes', 'attendues': 100, 'presences': 80, 'taux': 80.0},
  ],
  'dernieres_seances': [
    {'id': 1, 'code': 'INF101', 'debut': '2026-12-12T08:00:00.000000Z', 'attendues': 25, 'presences': 20, 'taux': 80.0},
    {'id': 2, 'code': 'INF204', 'debut': '2026-12-14T10:00:00.000000Z', 'attendues': 25, 'presences': 17, 'taux': 68.0},
    {'id': 3, 'code': 'INF101', 'debut': '2026-12-17T08:00:00.000000Z', 'attendues': 25, 'presences': 22, 'taux': 88.0},
  ],
};

const Map<String, dynamic> dashboardAdminFactice = {
  'indicateurs': {
    'etudiants': 52,
    'enseignants': 2,
    'cours': 6,
    'taux_presence': null,
    'pointages_refuses': 4,
  },
  'par_filiere': [
    {'id': 1, 'nom': 'Informatique de gestion', 'attendues': 300, 'presences': 240, 'taux': 80.0},
    {'id': 2, 'nom': 'Statistiques', 'attendues': 120, 'presences': 78, 'taux': 65.0},
  ],
  'presences_par_jour': [
    {'date': '2026-12-13', 'presences': 12},
    {'date': '2026-12-14', 'presences': 25},
    {'date': '2026-12-15', 'presences': 18},
    {'date': '2026-12-16', 'presences': 0},
    {'date': '2026-12-17', 'presences': 30},
  ],
};
const List<Map<String, dynamic>> filieresFactices = [
  {'id': 1, 'nom': 'Informatique de gestion'},
  {'id': 2, 'nom': 'Statistiques'},
];

const List<Map<String, dynamic>> enseignantsFactices = [
  {'id': 2, 'name': 'Enseignant 1'},
  {'id': 3, 'name': 'Enseignant 2'},
];

const List<Map<String, dynamic>> coursFactices = [
  {
    'id': 1, 'code': 'INF101', 'intitule': 'Développement mobile',
    'filiere': {'id': 1, 'nom': 'Informatique de gestion'},
    'enseignant': {'id': 2, 'name': 'Enseignant 1'},
  },
  {
    'id': 2, 'code': 'INF204', 'intitule': 'Base de données',
    'filiere': {'id': 1, 'nom': 'Informatique de gestion'},
    'enseignant': {'id': 3, 'name': 'Enseignant 2'},
  },
  {
    'id': 3, 'code': 'STA110', 'intitule': 'Probabilités',
    'filiere': {'id': 2, 'nom': 'Statistiques'},
    'enseignant': {'id': 3, 'name': 'Enseignant 2'},
  },
];

const List<Map<String, dynamic>> etudiantsFactices = [
  {'id': 4, 'name': 'Étudiant 1', 'email': 'etudiant1@example.com', 'cours_ids': [1, 2]},
  {'id': 5, 'name': 'Étudiant 2', 'email': 'etudiant2@example.com', 'cours_ids': [1]},
  {'id': 6, 'name': 'Étudiant 3', 'email': 'etudiant3@example.com', 'cours_ids': [2, 3]},
];

const List<Map<String, dynamic>> sallesFactices = [
  {'id': 1, 'nom': 'Salle A1', 'latitude': '6.3643', 'longitude': '2.4085', 'rayon': 120},
  {'id': 2, 'nom': 'Amphi 500', 'latitude': '6.3643', 'longitude': '2.4085', 'rayon': 120},
];