class Etudiant {
  final int id;
  final String name;
  final String email;
  final List<int> coursIds;

  const Etudiant({
    required this.id,
    required this.name,
    required this.email,
    this.coursIds = const [],
  });

  factory Etudiant.fromJson(Map<String, dynamic> json) {
    final ids = json['cours_ids'];
    final cours = json['cours'];

    List<int> liste = [];
    if (ids is List) {
      liste = ids.map((e) => (e as num).toInt()).toList();
    } else if (cours is List) {
      liste = cours
          .whereType<Map>()
          .map((c) => (c['id'] as num).toInt())
          .toList();
    }

    return Etudiant(
      id: json['id'] as int,
      name: (json['name'] ?? '') as String,
      email: (json['email'] ?? '') as String,
      coursIds: liste,
    );
  }

  /// Corps pour POST /etudiants et PUT /etudiants/{id}.
  /// Le mot de passe n'est envoyé que s'il est renseigné.
  Map<String, dynamic> toJson({String? password}) => {
        'name': name,
        'email': email,
        if (password != null && password.isNotEmpty) 'password': password,
        'cours_ids': coursIds,
      };
}